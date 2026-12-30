"""Активное окно в KDE Plasma. Единственная часть, привязанная к KWin."""

import sys
from pathlib import Path

import dbus
import dbus.service
from gi.repository import GLib

BUS_NAME = "local.TimeTracker"
SCRIPT = Path(__file__).with_name("kwin_script.js")
SCRIPT_NAME = "time-tracker"
RETRY_SECONDS = 2


class AlreadyRunning(Exception):
    pass


class KWinWindows(dbus.service.Object):
    def __init__(self, bus, on_window, on_title, on_no_window):
        try:
            # Не _name: этот атрибут занят в dbus.service.Object, и имя сразу освободилось бы.
            self._bus_name = dbus.service.BusName(BUS_NAME, bus, do_not_queue=True)
        except dbus.exceptions.NameExistsException:
            raise AlreadyRunning from None
        super().__init__(bus, "/Tracker")
        self._bus = bus
        self._on_window, self._on_title, self._on_no_window = on_window, on_title, on_no_window
        # Вызывается сразу и затем при каждом перезапуске KWin.
        bus.watch_name_owner("org.kde.KWin", self._kwin_changed)

    @dbus.service.method(BUS_NAME, in_signature="ss")
    def Window(self, app, title):
        self._on_window(str(app), str(title))

    @dbus.service.method(BUS_NAME, in_signature="s")
    def Title(self, title):
        self._on_title(str(title))

    @dbus.service.method(BUS_NAME)
    def NoWindow(self):
        self._on_no_window()

    def _kwin_changed(self, owner):
        if owner:
            if self._load():
                GLib.timeout_add_seconds(RETRY_SECONDS, self._load)
        else:
            self._on_no_window()

    def _scripting(self):
        return dbus.Interface(self._bus.get_object("org.kde.KWin", "/Scripting"),
                              "org.kde.kwin.Scripting")

    def _load(self):
        """Загрузить скрипт. Возвращает True, если нужно повторить (так ждёт GLib)."""
        try:
            scripting = self._scripting()
            scripting.unloadScript(SCRIPT_NAME)    # мог остаться после сбоя трекера
            number = scripting.loadScript(str(SCRIPT), SCRIPT_NAME, signature="ss")
            if number < 0:
                raise RuntimeError("KWin не принял скрипт")
            script = self._bus.get_object("org.kde.KWin", f"/Scripting/Script{number}")
            # Без ожидания ответа: скрипт сразу обращается к нам самим.
            dbus.Interface(script, "org.kde.kwin.Script").run(
                reply_handler=lambda: None,
                error_handler=lambda e: print(f"Скрипт KWin: {e}", file=sys.stderr))
            return False
        except (dbus.DBusException, RuntimeError) as e:
            print(f"Не удалось загрузить скрипт KWin, повторю: {e}", file=sys.stderr)
            return True

    def close(self):
        try:
            self._scripting().unloadScript(SCRIPT_NAME)
        except dbus.DBusException:
            pass

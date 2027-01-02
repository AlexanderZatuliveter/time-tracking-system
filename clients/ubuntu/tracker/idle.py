"""Простой, запрет гасить экран, блокировка и сон."""

import shutil
import subprocess
import sys

import dbus
from gi.repository import GLib

RESTART_SECONDS = 5
POLICY = "org.kde.Solid.PowerManagement.PolicyAgent"
POLICY_PATH = "/org/kde/Solid/PowerManagement/PolicyAgent"


class SwayIdle:
    """Сообщает on_idle, когда ввода не было seconds секунд, и on_resume при возвращении."""

    def __init__(self, seconds, on_idle, on_resume):
        if not shutil.which("swayidle"):
            raise FileNotFoundError("swayidle")
        self._command = ["swayidle", "-w", "-C", "/dev/null",
                         "timeout", str(seconds), "echo idle", "resume", "echo resume"]
        # Чтобы swayidle не остался жить после аварийного завершения трекера.
        if shutil.which("setpriv"):
            self._command = ["setpriv", "--pdeathsig", "TERM", *self._command]
        self._on_idle, self._on_resume = on_idle, on_resume
        self._closing = False
        self._start()

    def _start(self):
        self._process = subprocess.Popen(self._command, stdout=subprocess.PIPE, bufsize=0)
        GLib.io_add_watch(self._process.stdout, GLib.PRIORITY_DEFAULT,
                          GLib.IOCondition.IN | GLib.IOCondition.HUP, self._read)
        return False

    def _read(self, stream, _condition):
        line = stream.readline().strip()
        if self._closing:
            return False
        if line == b"idle":
            self._on_idle()
        elif line == b"resume":
            self._on_resume()
        elif not line:    # процесс завершился, например вместе с KWin
            code = self._process.wait()
            print(f"swayidle завершился ({code}), перезапускаю", file=sys.stderr)
            self._on_resume()
            GLib.timeout_add_seconds(RESTART_SECONDS, self._start)
            return False
        return True

    def close(self):
        self._closing = True
        self._process.terminate()


def watch_inhibitors(bus, on_change):
    """Запреты гасить экран (видео, звонки). swayidle не видит те, что поставлены через D-Bus."""

    def update(*_):
        try:
            policy = bus.get_object(POLICY, POLICY_PATH, introspect=False)
            active = policy.Get(POLICY, "ActiveInhibitions",
                                dbus_interface="org.freedesktop.DBus.Properties")
        except dbus.DBusException as e:
            print(f"Не удалось узнать о запретах гасить экран: {e}", file=sys.stderr)
            active = []
        on_change(any("idle" in str(item[0]).split(":") for item in active))

    bus.add_signal_receiver(update, "PropertiesChanged", "org.freedesktop.DBus.Properties",
                            POLICY, POLICY_PATH)
    bus.watch_name_owner(POLICY, lambda owner: update() if owner else on_change(False))


def watch_lock(bus, on_lock):
    bus.add_signal_receiver(lambda active: on_lock(bool(active)), "ActiveChanged",
                            "org.freedesktop.ScreenSaver", path="/ScreenSaver")
    try:
        saver = bus.get_object("org.freedesktop.ScreenSaver", "/ScreenSaver", introspect=False)
        on_lock(bool(saver.GetActive(dbus_interface="org.freedesktop.ScreenSaver")))
    except dbus.DBusException as e:
        print(f"Не удалось узнать о блокировке экрана: {e}", file=sys.stderr)


def watch_sleep(system_bus, on_sleep):
    system_bus.add_signal_receiver(lambda starting: on_sleep(bool(starting)), "PrepareForSleep",
                                   "org.freedesktop.login1.Manager", "org.freedesktop.login1")

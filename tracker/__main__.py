"""Запуск: python3 -m tracker run | report"""

import argparse
import os
import signal
import sys
import tomllib
from datetime import date, datetime, timedelta
from pathlib import Path

from .intervals import Timeline
from .report import render
from .storage import Storage

TICK_SECONDS = 5
SAVE_EVERY = timedelta(seconds=20)


def now():
    return datetime.now().astimezone().replace(microsecond=0)


def load_config():
    base = os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config"
    path = Path(base) / "time-tracker/config.toml"
    config = {"titles": True, "idle_seconds": 300}
    if path.exists():
        config.update(tomllib.loads(path.read_text(encoding="utf-8")))
    return config


def run():
    import dbus
    from dbus.mainloop.glib import DBusGMainLoop
    from gi.repository import GLib, GLibUnix

    from . import idle
    from .window_kwin import AlreadyRunning, KWinWindows

    config = load_config()
    titles = config["titles"]
    timeline = Timeline(idle_after=timedelta(seconds=config["idle_seconds"]))
    storage = Storage()
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    loop = GLib.MainLoop()
    saved_at = now()

    def save():
        nonlocal saved_at
        t = now()
        ready = timeline.take_ready(t)
        if ready:
            storage.append([i.to_dict() for i in ready])
        if ready or not timedelta(0) <= t - saved_at < SAVE_EVERY:
            storage.save_unfinished([i.to_dict() for i in timeline.unfinished()])
            saved_at = t

    def tick():
        timeline.tick(now())
        save()
        return True

    try:
        windows = KWinWindows(
            bus,
            on_window=lambda app, title: timeline.window(now(), app, title if titles else ""),
            on_title=lambda title: timeline.title(now(), title) if titles else None,
            on_no_window=lambda: timeline.no_window(now()))
    except AlreadyRunning:
        sys.exit("Трекер уже запущен")

    # Только теперь: файлы принадлежат единственному запущенному трекеру.
    storage.prepare()
    storage.recover()
    try:
        swayidle = idle.SwayIdle(config["idle_seconds"],
                                 on_idle=lambda: timeline.idle(now()),
                                 on_resume=lambda: timeline.resume(now()))
    except FileNotFoundError:
        windows.close()
        sys.exit("Не найден swayidle. Установите: sudo apt install swayidle")
    idle.watch_inhibitors(bus, lambda on: timeline.inhibit(now(), on))
    idle.watch_lock(bus, lambda on: timeline.pause(now(), "lock", on))
    idle.watch_sleep(dbus.SystemBus(), lambda on: timeline.pause(now(), "sleep", on))

    GLib.timeout_add_seconds(TICK_SECONDS, tick)
    for sig in (signal.SIGINT, signal.SIGTERM):
        GLibUnix.signal_add(GLib.PRIORITY_HIGH, sig, loop.quit)
    print(f"Трекер работает, данные: {storage.dir}", flush=True)
    loop.run()

    storage.append([i.to_dict() for i in timeline.stop(now())])
    storage.save_unfinished([])
    swayidle.close()
    windows.close()


def main():
    parser = argparse.ArgumentParser(prog="tracker", description="Трекер времени")
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("run", help="собирать данные")
    report = commands.add_parser("report", help="итоги за день")
    report.add_argument("day", nargs="?", type=date.fromisoformat, default=date.today(),
                        help="ГГГГ-ММ-ДД, по умолчанию сегодня")
    report.add_argument("--min", type=int, default=0, metavar="СЕКУНД",
                        help="не учитывать интервалы короче")
    args = parser.parse_args()
    if args.command == "run":
        run()
    else:
        print(render(args.day, Storage().read_day(args.day), args.min))


if __name__ == "__main__":
    main()

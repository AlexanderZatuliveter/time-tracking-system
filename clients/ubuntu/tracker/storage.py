"""Хранение интервалов: файл .jsonl на каждый день и файл незавершённых интервалов."""

import json
import os
import sys
from datetime import date
from pathlib import Path


def default_dir():
    base = os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share"
    return Path(base) / "time-tracker"


class Storage:
    def __init__(self, directory=None):
        self.dir = Path(directory or default_dir())
        self.state = self.dir / "current.json"

    def prepare(self):
        self.dir.mkdir(parents=True, exist_ok=True)
        self.dir.chmod(0o700)

    def day_file(self, day):
        return self.dir / f"{day}.jsonl"

    def append(self, records):
        """Дописать интервалы в файлы их дней."""
        by_day = {}
        for r in records:
            by_day.setdefault(r["start"][:10], []).append(r)
        for day, items in by_day.items():
            text = "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in items)
            fd = os.open(self.day_file(day), os.O_RDWR | os.O_APPEND | os.O_CREAT, 0o600)
            with os.fdopen(fd, "r+b") as f:
                size = f.seek(0, os.SEEK_END)
                if size:
                    f.seek(size - 1)
                    if f.read(1) != b"\n":    # строка оборвана сбоем питания
                        text = "\n" + text
                f.write(text.encode())
                f.flush()
                os.fsync(f.fileno())

    def save_unfinished(self, records):
        tmp = self.state.with_suffix(".tmp")
        fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(records, f, ensure_ascii=False)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, self.state)

    def load_unfinished(self):
        try:
            return json.loads(self.state.read_text(encoding="utf-8"))
        except FileNotFoundError:
            return []
        except ValueError:
            print(f"Повреждён {self.state}, пропускаю", file=sys.stderr)
            return []

    def recover(self):
        """После сбоя перенести незавершённые интервалы в файлы дней."""
        records = self.load_unfinished()
        known = {r["id"] for day in {r["start"][:10] for r in records} for r in self.read_file(day)}
        lost = [r for r in records if r["id"] not in known]
        self.append(lost)
        self.save_unfinished([])
        return lost

    def read_file(self, day):
        path = self.day_file(day)
        if not path.exists():
            return []
        records = []
        with path.open(encoding="utf-8", errors="replace") as f:
            for number, line in enumerate(f, 1):
                if not line.strip():
                    continue
                try:
                    records.append(json.loads(line))
                except ValueError:
                    print(f"{path}:{number}: повреждённая строка, пропускаю", file=sys.stderr)
        return records

    def read_day(self, day: date):
        """Все интервалы дня, включая ещё не записанные в файл дня."""
        unfinished = self.load_unfinished()
        records = {r["id"]: r for r in unfinished if r["start"][:10] == str(day)}
        records.update((r["id"], r) for r in self.read_file(day))
        return sorted(records.values(), key=lambda r: r["start"])

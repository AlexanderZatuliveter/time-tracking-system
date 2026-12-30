from datetime import date

from tracker.report import render, totals
from tracker.storage import Storage


def rec(id, app="a", seconds=10, day="2026-12-30"):
    return {"id": id, "start": f"{day}T12:00:00+02:00", "end": f"{day}T12:00:10+02:00",
            "seconds": seconds, "app": app, "title": 'кавычки " и\nперенос'}


def make(tmp_path):
    s = Storage(tmp_path / "data")
    s.prepare()
    return s


def test_append_by_day_and_permissions(tmp_path):
    s = make(tmp_path)
    s.append([rec("1"), rec("2", day="2026-12-31")])
    s.append([rec("3")])
    s.save_unfinished([])
    assert [r["id"] for r in s.read_file("2026-12-30")] == ["1", "3"]
    assert s.read_file("2026-12-31") == [rec("2", day="2026-12-31")]
    assert s.dir.stat().st_mode & 0o777 == 0o700
    assert {f.stat().st_mode & 0o777 for f in s.dir.iterdir()} == {0o600}


def test_torn_line(tmp_path):
    s = make(tmp_path)
    s.append([rec("1")])
    with s.day_file("2026-12-30").open("a") as f:
        f.write('{"id": "2", "sta')
    s.append([rec("3")])
    assert [r["id"] for r in s.read_file("2026-12-30")] == ["1", "3"]


def test_recover_without_duplicates(tmp_path):
    s = make(tmp_path)
    s.append([rec("1")])
    s.save_unfinished([rec("1"), rec("2")])
    assert len(s.read_day(date(2026, 12, 30))) == 2
    assert [r["id"] for r in s.recover()] == ["2"]
    assert s.recover() == []
    assert [r["id"] for r in s.read_file("2026-12-30")] == ["1", "2"]


def test_report_sum_matches_intervals():
    records = [rec("1", "a", 100), rec("2", "b", 3000), rec("3", "a", 2)]
    assert totals(records) == [("b", 3000), ("a", 102)]
    assert totals(records, min_seconds=5) == [("b", 3000), ("a", 100)]
    assert "0:51:42" in render("2026-12-30", records)
    assert "данных нет" in render("2026-12-30", [])

from datetime import datetime, timedelta

import pytest

from tracker.intervals import Timeline

T0 = datetime(2026, 12, 30, 12, 0).astimezone()


class Clock:
    """Двигает время с тиками каждые 5 секунд, как в настоящем трекере."""

    def __init__(self, start=T0):
        self.start = self.now = start
        self.line = Timeline()
        self.done = []

    def to(self, seconds):
        target = self.start + timedelta(seconds=seconds)
        while self.now + timedelta(seconds=5) < target:
            self.now += timedelta(seconds=5)
            self.line.tick(self.now)
            self.done += self.line.take_ready(self.now)
        self.now = target
        return self.line

    def at(self, seconds, event, *args):
        getattr(self.to(seconds), event)(self.now, *args)

    def finish(self, seconds):
        self.done += self.to(seconds).stop(self.now)
        return [(i.app, i.title, int((i.start - self.start).total_seconds()),
                 int((i.end - self.start).total_seconds())) for i in self.done]


@pytest.fixture
def c():
    return Clock()


def test_window_switch(c):
    c.at(0, "window", "a", "1")
    c.at(100, "window", "b", "2")
    c.at(103, "window", "a", "1")
    assert c.finish(200) == [("a", "1", 0, 100), ("b", "2", 100, 103), ("a", "1", 103, 200)]


def test_no_window(c):
    c.at(0, "window", "a", "1")
    c.at(50, "no_window")
    c.at(80, "window", "a", "1")
    assert c.finish(100) == [("a", "1", 0, 50), ("a", "1", 80, 100)]


def test_title_held(c):
    c.at(0, "window", "a", "1")
    c.at(20, "title", "2")
    assert c.finish(60) == [("a", "1", 0, 20), ("a", "2", 20, 60)]


def test_title_flicker(c):
    c.at(0, "window", "a", "1")
    for s in range(20, 60, 2):
        c.at(s, "title", f"spinner {s}")
    c.at(60, "title", "1")
    assert c.finish(100) == [("a", "1", 0, 100)]


def test_idle_closes_at_last_input(c):
    c.at(0, "window", "a", "1")
    c.at(1000, "idle")
    c.at(2000, "resume")
    assert c.finish(2100) == [("a", "1", 0, 700), ("a", "1", 2000, 2100)]


def test_idle_trims_changes_made_without_input(c):
    c.at(0, "window", "a", "1")
    c.at(800, "title", "(1) new message")
    c.at(900, "window", "b", "popup")
    c.at(1000, "idle")
    assert c.finish(1100) == [("a", "1", 0, 700)]


def test_window_change_while_away(c):
    c.at(0, "window", "a", "1")
    c.at(1000, "idle")
    c.at(1100, "window", "b", "2")
    c.at(1200, "title", "3")
    c.at(1300, "resume")
    assert c.finish(1400) == [("a", "1", 0, 700), ("b", "3", 1300, 1400)]


def test_video_is_not_idle(c):
    c.at(0, "window", "a", "1")
    c.at(100, "inhibit", True)
    c.at(400, "idle")
    c.at(3000, "inhibit", False)
    c.at(4000, "resume")
    assert c.finish(4100) == [("a", "1", 0, 3000), ("a", "1", 4000, 4100)]


def test_video_ended_before_idle(c):
    c.at(0, "window", "a", "1")
    c.at(10, "inhibit", True)
    c.at(200, "inhibit", False)
    c.at(310, "idle")
    assert c.finish(500) == [("a", "1", 0, 200)]


@pytest.mark.parametrize("reason", ["lock", "sleep"])
def test_pause(c, reason):
    c.at(0, "window", "a", "1")
    c.at(100, "pause", reason, True)
    c.at(200, "window", "b", "2")
    c.at(500, "pause", reason, False)
    assert c.finish(600) == [("a", "1", 0, 100), ("b", "2", 500, 600)]


def test_auto_lock_before_idle(c):
    c.at(0, "window", "a", "1")
    c.at(800, "pause", "lock", True)
    c.at(900, "idle")
    c.at(1500, "resume")
    c.at(1505, "pause", "lock", False)
    assert c.finish(1600) == [("a", "1", 0, 600), ("a", "1", 1505, 1600)]


def test_missed_sleep_is_not_counted(c):
    c.at(0, "window", "a", "1")
    c.to(100)
    c.now += timedelta(hours=8)
    c.line.tick(c.now)
    assert c.finish(8 * 3600 + 200) == [
        ("a", "1", 0, 95), ("a", "1", 8 * 3600 + 100, 8 * 3600 + 200)]


def test_clock_moved_back(c):
    c.at(0, "window", "a", "1")
    c.at(100, "tick")
    c.now -= timedelta(seconds=60)
    c.line.tick(c.now)
    assert c.finish(70) == [("a", "1", 0, 100), ("a", "1", 40, 70)]


def test_midnight():
    c = Clock(datetime(2026, 12, 30, 23, 59).astimezone())
    c.at(2, "window", "a", "1")
    assert c.finish(122) == [("a", "1", 2, 60), ("a", "1", 60, 122)]
    assert [str(i.start.date()) for i in c.done] == ["2026-12-30", "2026-12-31"]
    assert len({i.id for i in c.done}) == 2


def test_unfinished_covers_everything_not_taken(c):
    c.at(0, "window", "a", "1")
    c.at(100, "window", "b", "2")
    c.at(150, "tick")
    items = c.line.unfinished()
    assert [i.to_dict()["seconds"] for i in items] == [100, 50]
    # Тот же id при повторном сохранении и в итоговой записи.
    assert [i.id for i in items] == [i.id for i in c.line.stop(c.now)]

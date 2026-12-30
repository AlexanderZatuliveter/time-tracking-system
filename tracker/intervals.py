"""Правила учёта времени. Не зависит от системы: время и события приходят снаружи."""

import uuid
from dataclasses import dataclass, field, replace
from datetime import datetime, time, timedelta


@dataclass
class Interval:
    start: datetime
    end: datetime
    app: str
    title: str
    id: str = field(default_factory=lambda: str(uuid.uuid4()))

    def to_dict(self):
        return {
            "id": self.id,
            "start": self.start.isoformat(),
            "end": self.end.isoformat(),
            "seconds": int((self.end - self.start).total_seconds()),
            "app": self.app,
            "title": self.title,
        }


class Timeline:
    """Превращает события в интервалы.

    О простое становится известно с опозданием на idle_after, а за это время окно
    или заголовок могли смениться сами. Поэтому закрытые интервалы сначала лежат
    в буфере, где их ещё можно обрезать до момента последнего ввода.
    """

    def __init__(self, idle_after=timedelta(minutes=5), title_hold=timedelta(seconds=5),
                 max_gap=timedelta(seconds=30)):
        self.idle_after = idle_after
        self.title_hold = title_hold
        self.max_gap = max_gap
        self._window = None          # (app, title) — последнее, что сообщила система
        self._current = None         # открытый интервал
        self._title_since = None     # с какого момента заголовок отличается от записанного
        self._closed = []            # буфер закрытых интервалов
        self._pauses = set()         # блокировка, сон
        self._idle = False
        self._inhibited = False
        self._inhibit_end = None
        self._seen = None            # время последнего события или тика

    # --- события ---

    def window(self, now, app, title):
        self._advance(now)
        if self._current and self._window == (app, title):
            return
        self._close(now)
        self._window = (app, title)
        self._open(now)

    def no_window(self, now):
        self._advance(now)
        self._close(now)
        self._window = None

    def title(self, now, title):
        self._advance(now)
        if self._window is None or self._window[1] == title:
            return
        self._window = (self._window[0], title)
        if self._current:
            self._title_since = None if title == self._current.title else now

    def idle(self, now):
        """Ввода не было idle_after."""
        self._advance(now)
        if self._idle:
            return
        self._idle = True
        if not self._inhibited:
            cut = now - self.idle_after
            if self._inhibit_end:    # до конца видео человек считался присутствующим
                cut = max(cut, self._inhibit_end)
            self._cut(cut)

    def resume(self, now):
        self._advance(now)
        self._idle = False
        self._open(now)

    def inhibit(self, now, on):
        """Приложение запретило (или снова разрешило) гасить экран."""
        self._advance(now)
        if on == self._inhibited:
            return
        self._inhibited = on
        if on:
            self._open(now)
        else:
            self._inhibit_end = now
            if self._idle:
                self._close(now)

    def pause(self, now, reason, on):
        self._advance(now)
        if on:
            self._pauses.add(reason)
            self._close(now)
        else:
            self._pauses.discard(reason)
            self._open(now)

    def tick(self, now):
        self._advance(now)

    # --- результаты ---

    def take_ready(self, now):
        """Забрать интервалы, которые простой уже не сможет обрезать."""
        limit = now - self.idle_after - timedelta(seconds=10)
        ready = [i for i in self._closed if self._idle or i.end <= limit]
        self._closed = [i for i in self._closed if i not in ready]
        return ready

    def unfinished(self):
        """Всё, что ещё не отдано через take_ready, — для сохранения на случай сбоя."""
        result = list(self._closed)
        if self._current and self._seen > self._current.start:
            result.append(replace(self._current, end=self._seen))
        return result

    def stop(self, now):
        self._advance(now)
        self._close(now)
        self._window = None
        result, self._closed = self._closed, []
        return result

    # --- внутреннее ---

    def _advance(self, now):
        last, self._seen = self._seen, now
        if last is None or not self._current:
            return
        if now < last or now - last > self.max_gap:
            # Тиков не было: компьютер спал либо перевели часы. Это время не считаем.
            self._close(last)
            self._open(now)
            return
        if self._title_since and now - self._title_since >= self.title_hold:
            at = max(self._title_since, self._current.start)
            self._close(at)
            self._open(at)
        if now.date() > self._current.start.date():
            app, title = self._current.app, self._current.title
            since = self._title_since
            midnight = datetime.combine(now.date(), time()).astimezone()
            self._close(midnight)
            self._current = Interval(midnight, midnight, app, title)
            self._title_since = since

    def _open(self, now):
        away = self._pauses or (self._idle and not self._inhibited)
        if self._current or away or self._window is None:
            return
        self._current = Interval(now, now, *self._window)
        self._title_since = None

    def _close(self, at):
        if self._current and at > self._current.start:
            self._closed.append(replace(self._current, end=at))
        self._current = None
        self._title_since = None

    def _cut(self, at):
        self._close(at)
        self._closed = [replace(i, end=min(i.end, at)) for i in self._closed if i.start < at]

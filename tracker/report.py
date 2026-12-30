"""Итоги дня по приложениям."""

from collections import Counter


def totals(records, min_seconds=0):
    result = Counter()
    for r in records:
        if r["seconds"] >= min_seconds:
            result[r["app"]] += r["seconds"]
    return result.most_common()


def clock(seconds):
    return f"{seconds // 3600}:{seconds // 60 % 60:02}:{seconds % 60:02}"


def render(day, records, min_seconds=0):
    rows = totals(records, min_seconds)
    if not rows:
        return f"{day}: данных нет"
    total = sum(s for _, s in rows)
    width = max(len("Всего"), *(len(app) for app, _ in rows))
    lines = [f"{day}", ""]
    lines += [f"{app:<{width}}  {clock(s):>8}  {s / total:>4.0%}" for app, s in rows]
    lines += ["", f"{'Всего':<{width}}  {clock(total):>8}"]
    return "\n".join(lines)

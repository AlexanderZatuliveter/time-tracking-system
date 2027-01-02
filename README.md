# Time Tracking System

Система учёта времени: клиенты сами записывают, какое приложение активно и сколько, сервер хранит данные, сайт показывает статистику, отчёты и графики.

| Папка | Что это |
|---|---|
| [clients/ubuntu](clients/ubuntu/) | Клиент для Ubuntu (KDE Plasma), работает локально |
| [clients/windows](clients/windows/) | Клиент для Windows, не начат |
| [clients/android](clients/android/) | Клиент для Android, не начат |
| [db](db/) | База PostgreSQL, деплой через [DbLive](https://zacoders.github.io/DbLive/), не начата |
| [api](api/) | API на FastAPI, не начат |
| [web](web/) | Сайт на React, не начат |
| [importers/clockify](importers/clockify/) | Временный загрузчик данных из Clockify, не начат |

Серверная часть будет запускаться через Docker Compose.

Описание и архитектура: [CLAUDE.md](CLAUDE.md). Задачи и открытые вопросы: [TASKS.md](TASKS.md).

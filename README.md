# Time Tracking System

Система учёта времени: клиенты сами записывают, какое приложение активно и сколько, сервер хранит данные, сайт показывает статистику, отчёты и графики.

| Папка | Что это |
|---|---|
| [clients/ubuntu](clients/ubuntu/) | Клиент для Ubuntu (KDE Plasma), работает локально |
| [clients/windows](clients/windows/) | Клиент для Windows, не начат |
| [clients/android](clients/android/) | Клиент для Android, не начат |
| [db](db/) | База PostgreSQL, деплой через [DbLive](https://zacoders.github.io/DbLive/), таблицы готовы |
| [api](api/) | API на FastAPI, не начат |
| [web](web/) | Сайт на React, не начат |
| [importers/clockify](importers/clockify/) | Временный загрузчик данных из Clockify, не начат |
| [deploy/stg](deploy/stg/) | Выкладка на домашний сервер через GitHub Actions |

Серверная часть запускается через Docker Compose, пока в ней только база: скопируйте `.env.example` в `.env`, задайте `POSTGRES_PASSWORD` и выполните `docker compose up -d`.

Описание и архитектура: [CLAUDE.md](CLAUDE.md). Задачи: [.tasks](.tasks/).

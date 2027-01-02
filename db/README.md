# База данных

PostgreSQL 19, деплой через Docker-образ [DbLive](https://zacoders.github.io/DbLive/docker/).

```
db/
├── README.md
└── scripts/            # монтируется в /scripts
    ├── settings.json   # настройки DbLive
    ├── Migrations/     # таблицы: 20270102150000.create-users.sql
    └── Tests/          # тесты ограничений, setup.test.sql выполняется перед каждым
```

В корне `scripts/` не должно быть других файлов: DbLive остановит деплой. Поэтому этот README лежит уровнем выше. Функции и представления с тестами появятся в `scripts/Code/`.

## Запуск

Из корня репозитория. В `.env` нужен `POSTGRES_PASSWORD`, образец в `.env.example`.

```bash
docker compose up -d                 # поднять базу и применить новые миграции
docker compose run --rm db-test      # тесты во временных базах, основную не трогают
docker compose exec postgres psql -U time_tracking
```

Для отладки база доступна на `127.0.0.1:5434`, порт меняет `POSTGRES_PORT`.

## Изменение схемы

Применённую миграцию не редактировать: DbLive сверяет контрольные суммы. Любое изменение таблиц — новый файл `yyyyMMddHHmmss.описание.sql`.

## Таблицы

| Таблица | Что хранит |
|---|---|
| `users` | пользователи, `password_hash` пуст, пока пароль не задан |
| `projects`, `tasks`, `tags` | общие справочники |
| `devices` | устройства, на которых работают наши клиенты |
| `time_entries` | записи времени из Clockify и от наших клиентов, источник в `source` |
| `time_entry_tags` | теги записей |
| `project_rules` | личные правила, по которым записи клиентов получают проект |

# База данных

Не начата. PostgreSQL, деплой через Docker-образ [DbLive](https://zacoders.github.io/DbLive/docker/).

Скрипты будут лежать в `scripts/`:

```
db/
├── README.md
└── scripts/            # монтируется в /scripts
    ├── settings.json   # настройки DbLive, необязательно
    ├── Migrations/     # 20270102120000.create-users.sql
    ├── Code/           # get_user.sql и тест get_user.test.sql
    └── Tests/
```

В корне `scripts/` не должно быть других файлов: DbLive остановит деплой. Поэтому этот README лежит уровнем выше.

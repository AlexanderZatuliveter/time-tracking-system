# Stg

Домашний сервер с Docker, виртуальная машина Ubuntu в локальной сети. На нём же работает air-quality. Пока stg и есть основной сервер: настоящие данные лежат здесь.

После push в `main` GitHub Actions ([deploy-stg.yml](../../.github/workflows/deploy-stg.yml)) прогоняет SQL-тесты и запускает [deploy.sh](deploy.sh) на самом сервере через runner. Изменения только в задачах, документации и `clients/` выкладку не запускают.

## Подготовка, один раз

Порядок важен: сначала настройки безопасности, потом runner, и только потом push с workflow. Репозиторий публичный, а runner имеет доступ ко всему серверу.

### 1. Безопасность. Владелец репозитория

На GitHub, в Settings репозитория:

1. **General → Features → Pull requests:** выбрать **Collaborators only**.
2. **Actions → General → Approval for running fork pull request workflows:** выбрать **Require approval for all external contributors** и нажать **Save**.

Первую настройку может проверить любой участник, ответ не должен быть `all`:

```bash
gh api repos/AlexanderZatuliveter/time-tracking-system --jq .pull_request_creation_policy
```

Права на запись в репозиторий давайте только тем, кому доверяете сервер: участник может запустить на runner любой код.

### 2. Environment и пароль базы. Владелец репозитория

1. **Settings → Environments → New environment**, имя `stg`.
2. **Deployment branches and tags → Selected branches and tags → Add deployment branch or tag rule**, имя `main`.
3. **Environment secrets → Add environment secret**, имя `POSTGRES_PASSWORD`. Только латинские буквы и цифры, не тот пароль, что на рабочем компьютере. Сгенерировать: `openssl rand -hex 24`.

Если запустить workflow раньше, GitHub сам создаст environment `stg` без ограничения по ветке. Тогда добавьте правило для `main` вручную.

### 3. Runner. Владелец репозитория и администратор сервера

1. Владелец открывает **Settings → Actions → Runners → New self-hosted runner** и передаёт администратору токен: значение после `--token`. Он действует час. Остальные команды с той страницы не нужны.
2. Администратор из корня репозитория:

   ```bash
   scp deploy/stg/setup-runner.sh ubuntu-docker:
   ssh -t ubuntu-docker "sudo bash setup-runner.sh"
   ```

   Скрипт спросит пароль для `sudo`, затем токен. Он создаёт `/opt/time-tracking` и регистрирует runner в `/opt/actions-runner-time-tracking`. Повторный запуск безопасен.
3. Проверка: в **Settings → Actions → Runners** runner с меткой `time-tracking-stg` в статусе **Idle**.

### 4. Первая выкладка

Push в `main` или **Actions → deploy-stg → Run workflow**. После неё миграции не редактируются: любое изменение таблиц идёт новой миграцией.

Один раз после первой выкладки перезагрузите сервер и проверьте, что база и runner поднялись сами. Перезагрузка затронет и air-quality.

## Если выкладка не прошла

Лог запуска на GitHub видят все, поэтому там только состояние контейнеров. Подробности на сервере:

```bash
ssh ubuntu-docker
cd /opt/time-tracking
cat db-deploy.log                         # последнее обновление базы
docker compose ps -a
docker compose logs --tail 100 postgres
```

- **Не прошла миграция.** База остаётся на прежней схеме, выкладка останавливается. Исправьте миграцию и сделайте push.
- **`deploy-stg` долго стоит в очереди.** Runner выключен или завис. Завис он может незаметно: служба работает, а на GitHub он Offline. Перезапуск:

  ```bash
  sudo systemctl restart "$(cat /opt/actions-runner-time-tracking/.service)"
  ```

## Обслуживание

**База с рабочего компьютера.** Открыть туннель и подключаться к `localhost:15434`, пользователь и база `time_tracking`, пароль в `/opt/time-tracking/.env`:

```bash
ssh -N -L 15434:127.0.0.1:5434 ubuntu-docker
```

**Откат.** `git revert` и push, но файлы применённых миграций оставить. База назад не откатывается: если в репозитории нет уже применённой миграции, DbLive завершится с ошибкой. По той же причине не поможет перезапуск старого запуска на GitHub, если после него были миграции.

**Сменить пароль базы.** Образ PostgreSQL берёт пароль из `.env` только при создании базы, поэтому менять его нужно в двух местах:

1. На сервере: `docker compose exec postgres psql -U time_tracking`, затем `\password`.
2. Владелец репозитория записывает тот же пароль в секрет `POSTGRES_PASSWORD` и запускает `deploy-stg`.

**Новый сервис.** Если ему нужна папка из репозитория, добавьте её в `--include` в `deploy.sh`. Новый секрет добавляется в environment `stg`, в `deploy-stg.yml` и в запись `.env` в `deploy.sh`.

**Не выполнять `docker system prune`:** на сервере работают и другие проекты.

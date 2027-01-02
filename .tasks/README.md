# Порядок работ

Номер задачи служит идентификатором, порядок задан здесь. Статус записан в файле задачи. Готовые задачи лежат в `done/`.

## 1. База в Docker

1. [007](done/007-db-docker-compose.md) PostgreSQL и DbLive в Docker Compose, вместе с первой миграцией из 001
2. [001](done/001-db-clockify-schema.md) Схема на основе структуры Clockify
3. [005](done/005-db-users.md) Пользователи
4. [002](done/002-db-client-data-fields.md) Поля для данных наших клиентов
5. [006](done/006-db-external-ids.md) Внешние идентификаторы
6. [003](done/003-db-project-rules.md) Правила проектов
7. [004](done/004-db-manual-project-flag.md) Отметка о проекте, выбранном вручную
8. [032](done/032-db-companies.md) Компании с изолированными данными
9. [033](033-deploy-stg.md) Выкладка на stg

Загрузчику не нужны 003 и 004, но правила мы учитываем в схеме с самого начала. Выкладка идёт до загрузчика: он должен работать постоянно, поэтому ему нужен сервер.

## 2. Загрузчик Clockify

1. [015](015-clockify-api-research.md) Проверить API на живом ключе
2. [016](016-clockify-hourly-service.md) Сервис с запуском раз в час
3. [017](017-clockify-request-budget.md) Счётчик запросов
4. [018](018-clockify-rate-limit-stop.md) Остановка при превышении лимита
5. [023](023-clockify-map-users.md) Сопоставление пользователей
6. [020](020-clockify-reference-data.md) Проекты, задачи и теги
7. [021](021-clockify-write-entries.md) Запись в базу без дублей
8. [022](022-clockify-sync-changes.md) Перенос правок и удалений
9. [019](019-clockify-history-backfill.md) Загрузка истории

Счётчик и остановка идут до первой загрузки, чтобы при отладке не исчерпать лимит всего рабочего пространства.

## 3. Сайт на данных Clockify

1. [012](012-api-password-login.md) Вход по паролю в API
2. [014](014-api-report-data.md) Данные для отчётов
3. [025](025-web-password-login.md) Страница входа
4. [026](026-web-reports.md) Статистика, отчёты и графики

## 4. Данные наших клиентов

1. [013](013-api-client-auth.md) Авторизация клиентов
2. [008](008-api-receive-intervals.md) Приём интервалов
3. [028](028-ubuntu-send-intervals.md) Отправка из клиента для Ubuntu
4. [009](009-api-apply-project-rules.md) Определение проекта по правилам
5. [011](011-api-manual-project-edit.md) Ручное исправление проекта
6. [010](010-api-manage-project-rules.md) Управление правилами и пересчёт
7. [027](027-web-projects-and-rules.md) Настройка проектов и правил на сайте
8. [029](029-windows-client.md) Клиент для Windows
9. [030](030-android-client.md) Клиент для Android

## 5. Позже

- [024](024-clockify-switch-off.md) Отключить загрузчик, когда закончится переходный период
- [031](031-auth-google-login.md) Вход через Google

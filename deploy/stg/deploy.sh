#!/usr/bin/env bash
# Выкладка на stg. Запускает job deploy-stg (.github/workflows/deploy-stg.yml) на runner сервера.
# При любой ошибке останавливается. Вывод попадает в публичный лог GitHub, поэтому вывод db-deploy
# пишется в файл на сервере: в тексте ошибки SQL могут оказаться данные из базы.
#
# Переменные:
#   POSTGRES_PASSWORD  пароль базы, секрет из environment stg
#   DEPLOY_DIR         папка выкладки, по умолчанию /opt/time-tracking
set -euo pipefail
# .env и лог читают владелец и группа docker, остальные нет
umask 027

deploy_dir="${DEPLOY_DIR:-/opt/time-tracking}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

fail() { echo "::error::$*"; exit 1; }

if [[ ! ${POSTGRES_PASSWORD:-} =~ ^[A-Za-z0-9]+$ ]]; then
    fail "Секрет POSTGRES_PASSWORD в environment stg не задан или содержит не только латинские буквы и цифры"
fi
if [[ ! -w $deploy_dir ]]; then
    fail "Нет папки $deploy_dir или прав на запись в неё, её создаёт deploy/stg/setup-runner.sh"
fi

echo "== Файлы"
# Копируется только перечисленное в --include, остальное в папке выкладки удаляется, кроме .env и лога.
# Если сервису в docker-compose.yml нужна ещё одна папка, её надо добавить сюда.
# Права: DbLive читает скрипты не от root, а группу docker новым файлам даёт setgid (2755).
rsync -rtp --chmod=D2755,F644 --delete --delete-excluded \
    --filter='protect /.env' \
    --filter='protect /db-deploy.log' \
    --include='/docker-compose.yml' \
    --include='/db/' --include='/db/scripts/***' \
    --exclude='*' \
    "$repo_root/" "$deploy_dir/"

cd "$deploy_dir"
printf 'POSTGRES_PASSWORD=%s\n' "$POSTGRES_PASSWORD" > .env.new
chmod 640 .env.new
mv .env.new .env

show_state() {
    echo "== Контейнеры"
    docker compose ps -a --format 'table {{.Service}}\t{{.State}}\t{{.Status}}' || true
}
trap 'rc=$?; if (( rc != 0 )); then show_state; fi' EXIT

echo "== Образы"
docker compose pull --quiet --ignore-buildable
docker compose build --quiet --pull

echo "== База"
# Отдельным шагом: docker compose up -d возвращает 0, даже если db-deploy завершился с ошибкой.
if ! docker compose run --rm -T db-deploy < /dev/null > db-deploy.log 2>&1; then
    fail "База не обновлена, выкладка остановлена. Подробности на сервере: $deploy_dir/db-deploy.log"
fi
echo "База обновлена"

echo "== Сервисы"
docker compose up -d --remove-orphans
# up -d запускает db-deploy ещё раз, менять ему уже нечего. Ждём, чтобы он не работал после выкладки
# и чтобы его ошибка не осталась незамеченной.
if [[ $(docker wait "$(docker compose ps -aq db-deploy)") != 0 ]]; then
    fail "Повторный запуск db-deploy завершился с ошибкой, лог на сервере: docker compose logs db-deploy"
fi

show_state
echo "Выложен коммит $(git -C "$repo_root" rev-parse --short HEAD)"

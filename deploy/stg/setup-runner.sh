#!/usr/bin/env bash
# Готовит сервер к выкладке, один раз:
#   sudo bash setup-runner.sh
# Спросит токен регистрации runner. Токен получает владелец репозитория, он действует час:
# Settings → Actions → Runners → New self-hosted runner, значение после --token.
#
# До запуска должны быть включены настройки безопасности репозитория, см. deploy/stg/README.md.
#
# Создаёт папку выкладки /opt/time-tracking и регистрирует отдельный GitHub Actions runner
# в /opt/actions-runner-time-tracking. Сервер общий с air-quality: его runner, контейнеры и настройки Docker
# скрипт не трогает и пакеты не ставит. Повторный запуск безопасен, сделанные шаги пропускаются.
set -euo pipefail

repo_url="https://github.com/AlexanderZatuliveter/time-tracking-system"
runner_label="time-tracking-stg"
runner_user="github-runner"     # общий с air-quality: доступ к Docker всё равно даёт обоим весь сервер
runner_dir="/opt/actions-runner-time-tracking"
deploy_dir="/opt/time-tracking"

if [[ $EUID -ne 0 ]]; then
    echo "Запустите от root: sudo bash $0" >&2
    exit 1
fi
for tool in docker rsync git curl; do
    if ! command -v "$tool" > /dev/null; then
        echo "Не найден $tool, установите его и запустите скрипт снова" >&2
        exit 1
    fi
done

echo "== Пользователь $runner_user и папка $deploy_dir"
id "$runner_user" &> /dev/null || useradd --create-home --shell /bin/bash "$runner_user"
usermod -aG docker "$runner_user"
# setgid: файлы внутри получают группу docker, и администратор может работать с docker compose без sudo
install -d -o "$runner_user" -g docker -m 2755 "$deploy_dir"

echo "== Runner"
if [[ ! -f $runner_dir/.runner ]]; then
    case $(uname -m) in
        x86_64)  arch=x64 ;;
        aarch64) arch=arm64 ;;
        *) echo "Неизвестная архитектура $(uname -m)" >&2; exit 1 ;;
    esac
    token=""
    read -rsp "Токен регистрации runner: " token || true
    echo
    if [[ -z $token ]]; then
        echo "Токен не введён" >&2
        exit 1
    fi
    version=$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest \
        | sed -n 's/.*"tag_name": *"v\([^"]*\)".*/\1/p')
    if [[ -z $version ]]; then
        echo "Не удалось узнать последнюю версию runner" >&2
        exit 1
    fi
    echo "Версия $version ($arch)"
    install -d -o "$runner_user" -g "$runner_user" "$runner_dir"
    curl -fsSL "https://github.com/actions/runner/releases/download/v$version/actions-runner-linux-$arch-$version.tar.gz" \
        | sudo -u "$runner_user" tar -xz -C "$runner_dir"
    cd "$runner_dir"
    # Если не хватает библиотек, config.sh скажет, какой командой их поставить
    sudo -u "$runner_user" ./config.sh --unattended --url "$repo_url" --token "$token" \
        --name "$(hostname)" --labels "$runner_label" --replace
fi

cd "$runner_dir"
if [[ ! -f .service ]]; then
    ./svc.sh install "$runner_user"
fi
./svc.sh start

echo
echo "Готово. Проверьте на GitHub: Settings → Actions → Runners, runner с меткой $runner_label в статусе Idle."

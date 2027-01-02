# Клиент для Ubuntu

Фоновая программа для Kubuntu (Plasma 6, Wayland). Записывает активное приложение в файлы `~/.local/share/time-tracker/ГГГГ-ММ-ДД.jsonl`. На сервер пока ничего не отправляет.

## Запуск

Нужны системный Python 3.14 с библиотеками `dbus` и `gi`, а также `swayidle`:

```bash
sudo apt install swayidle
python3 -m tracker run
python3 -m tracker report            # за сегодня
python3 -m tracker report 2026-12-30 # за указанный день
```

## Автозапуск

В `time-tracker.service` указан путь `~/Projects/time_tracker/clients/ubuntu`. Если репозиторий лежит в другом месте, исправьте `WorkingDirectory`.

```bash
cp time-tracker.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now time-tracker
```

## Настройки

Файл `~/.config/time-tracker/config.toml`, необязательный:

```toml
titles = true       # записывать заголовки окон
idle_seconds = 300  # через сколько секунд без ввода считать простоем
```

## Тесты

```bash
python3 -m pytest
```

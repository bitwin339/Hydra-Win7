# Hydra Win7

Windows 7–совместимый порт/клиент **Hydra Launcher**. Отдельный репозиторий: здесь живёт Win7-порт и автоматически синхронизируемые исходники официального Hydra.

## Ветки

| Ветка | Что внутри |
| --- | --- |
| `main` (по умолчанию) | Win7-порт: рабочий клиент `win7-client/`, документация порта [`PORTING.md`](PORTING.md), автосинхронизация и сборка |
| `upstream` | Автоматически обновляемая копия исходников официального [`hydralauncher/hydra`](https://github.com/hydralauncher/hydra) последнего релиза + `UPSTREAM.txt` |

## Как приходят все обновления Hydra

- Workflow [`.github/workflows/sync-upstream.yml`](.github/workflows/sync-upstream.yml) каждые 4 часа (и вручную через `workflow_dispatch`) проверяет свежий релиз `hydralauncher/hydra`.
- Если вышел новый релиз — workflow скачивает официальный исходник тега, обновляет ветку **`upstream`** (зеркало исходников) и `upstream.json` в `main`.
- Клиент `win7-client/` использует публичный API Hydra (`api.hydralauncher.gg`), поэтому каталог, обложки, рейтинги, загрузки, статистика, арты и ссылки `hydralauncher://...` всегда актуальны без пересборки.

## Что уже работает на Windows 7

Официальный Hydra последних версий не запускается на Windows 7: Hydra Neo 5.x — Rust/GPUI (Windows 10/11, DX12/Vulkan), Hydra 4.4.3 — Electron 41 (только Windows 10/11; последний Electron с Windows 7 — 22). Подробный план порта — в [`PORTING.md`](PORTING.md).

В `win7-client/` — самостоятельный Windows 7-клиент на Python 3.8 + Tkinter (без Electron и Rust):

- **раздел «Hydra»** — официальный каталог Hydra: поиск, популярные игры, обложки, жанры, год, «Показать ещё»;
- **карточка Hydra** — официальные постеры, рейтинг и отзывы, загрузки, игроки онлайн, разработчик, издатель, жанры, кнопка «Открыть в Hydra» (`hydra.la`), а также скриншоты геймплея, системные требования и вес из Steam;
- **Sources Hydra** — встроенный каталог из 12 публичных источников, автоподключение по `hydralauncher://install-source?urls=...`, поиск по всем источникам;
- из карточки Hydra можно **добавить игру в библиотеку и скачать** её, если она есть в подключённых Sources;
- в карточке нашего «Каталога» — строка **«В каталоге Hydra»** (рейтинг, загрузки, жанры, год) с кнопкой «Открыть»;
- протокол **`hydralauncher://run?shop=steam&objectId=<id>`** открывает карточку игры из официального каталога Hydra;
- библиотека, загрузки (`libtorrent 2.0.9`), Big Picture, коллекции, избранное, учёт времени, экспорт/импорт.

## Запуск на Windows 7

Требуется Windows 7 SP1 x64 и Python 3.8.10 x64.

```bat
cd win7-client
pip install -r requirements.txt
run.bat
```

или

```bat
cd win7-client
python launcher.py
```

Без Pillow работают PNG/GIF-обложки, без libtorrent — внешний торрент-клиент.

## Сборка exe

```bat
cd win7-client
build_win7.bat
```

Результат: `win7-client\dist\HydraWin7.exe` (PyInstaller 5.13.2, onefile, иконка `win7-client\assets\app.ico`). Также есть workflow **Build Hydra Win7 client** (вручную или по тегу `v*`) — собирает `HydraWin7.exe` и загружает артефакт.

## Структура

```
.github/workflows/sync-upstream.yml   — автосинхронизация официального Hydra в ветку upstream
.github/workflows/build-win7-client.yml — сборка HydraWin7.exe
upstream.json                         — последний релиз официального Hydra (обновляется автоматически)
PORTING.md                            — план и статус порта Hydra на Windows 7
win7-client/                          — Windows 7-клиент (Python 3.8 / Tkinter)
  hydra_win7/hydra_api.py             — клиент публичного API Hydra (api.hydralauncher.gg)
  hydra_win7/hydra_page.py            — страница «Hydra»
  hydra_win7/cover_service.py         — Steam: обложки, скриншоты, требования, вес
  hydra_win7/storage.py               — библиотека, настройки, источники
  hydra_win7/gui.py                   — интерфейс и карточки игр
  tests/                              — 82 теста
```

## Лицензия и оговорка

- Ветка `upstream` содержит исходники Hydra Launcher под лицензией Apache 2.0 с Commons Clause; файлы `LICENSE` и `NOTICE` сохраняются в ветке `upstream`.
- `win7-client` — независимый Windows 7-клиент, использующий публичные API и протокол Hydra; не является официальным продуктом Hydra Launcher.

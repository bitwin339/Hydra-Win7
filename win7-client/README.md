# Hydra Win7 client

Windows 7–совместимый клиент Hydra на Python 3.8 + Tkinter (без Electron и Rust), использующий публичный API официального Hydra (`api.hydralauncher.gg`).

## Возможности

- раздел **«Hydra»**: поиск и популярные игры официального каталога Hydra, обложки, жанры, год, «Показать ещё»; кэш `hydra_cache/`;
- **карточка Hydra**: официальные постеры, рейтинг и отзывы, загрузки, игроки онлайн, разработчик/издатель, кнопка «Открыть в Hydra»; ниже — скриншоты геймплея, системные требования и вес из Steam;
- **Sources Hydra**: встроенный каталог из 12 публичных JSON-источников, автоподключение по `hydralauncher://install-source?urls=...`, поиск по всем источникам;
- **«Добавить в библиотеку» → «Скачать»** из карточки Hydra, если игра есть в подключённых Sources;
- строка **«В каталоге Hydra»** в карточке нашего «Каталога» (рейтинг, загрузки, жанры, год);
- протокол **`hydralauncher://run?shop=steam&objectId=<id>`**;
- библиотека, загрузки (`libtorrent 2.0.9`), Big Picture, коллекции, избранное, учёт времени, экспорт/импорт.

## Запуск

Нужен Windows 7 SP1 x64 и Python 3.8.10 x64.

```bat
pip install -r requirements.txt
run.bat
```

или `python launcher.py`.

Данные хранятся в `%APPDATA%\HydraWin7` (переменная `HYDRA_WIN7_DATA_DIR` переопределяет папку).

## Сборка exe

```bat
build_win7.bat
```

Результат — `dist\HydraWin7.exe` (PyInstaller 5.13.2, onefile). Сборка также доступна через workflow `Build Hydra Win7 client` в корне репозитория.

## Тесты

```bat
python -m unittest discover -s tests
```

82 теста (Python 3.8 и 3.14).

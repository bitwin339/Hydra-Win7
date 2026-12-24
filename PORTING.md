# Порт Hydra Launcher на Windows 7 — план и статус

## 1. Почему официальный Hydra не запускается на Windows 7

| Версия Hydra | Технологии | Минимальная ОС |
| --- | --- | --- |
| Hydra Neo 5.x (текущая, v5.0.4) | Rust (edition 2024), GPUI (`gpui-ce`), wgpu, FFmpeg, нативный GPU-рендер | Windows 10/11 x64 |
| Hydra 4.4.3 | Electron 41 (Chromium 142+, Node 24), Rust NAPI-аддон `hydra-native`, `classic-level`, `sharp` 0.35 | Windows 10/11 x64 |
| Electron 22.3.27 | последняя ветка Electron с поддержкой Windows 7 SP1 / 8 / 8.1 | Windows 7 SP1+ |

Ограничения Windows 7:

- нет DirectX 12 и полноценного Vulkan на большинстве драйверов эпохи Win7 (GPUI/wgpu рендер Hydra Neo рассчитан на современные GPU-API);
- Rust edition 2024 и актуальные тулчейны не поддерживают Windows 7 как хост/цель по умолчанию (нужен tier-3 `x86_64-win7-windows-msvc` + `build-std`);
- Electron 41 и Chromium 142 не запускаются на Windows 7 (нужен Electron 22 / Chromium 108);
- современные зависимости (`sharp` 0.35, `classic-level` 2.x, `file-type` 21 и др.) требуют Node 18+/20+, а Electron 22 несёт Node 16.17;
- нативные аддоны (`hydra-native`, торрент-мост, FFmpeg) нужно пересобирать под Win7-совместимый рантайм.

## 2. Что уже сделано (этап 0)

В ветке `main` лежит рабочий Windows 7-клиент `win7-client/` (Python 3.8 + Tkinter, без Electron/Rust):

- публичный API официального Hydra (`api.hydralauncher.gg`): поиск `POST /catalogue/search`, подсказки, карточки `/games/{shop}/{objectId}`, статистика `/stats`, ассеты `/assets`;
- страница «Hydra» с официальным каталогом и карточкой игры (рейтинг, отзывы, загрузки, игроки онлайн, разработчик, издатель, жанры, постер, ссылка на `hydra.la`);
- интеграция с Sources: «Добавить в библиотеку» → «Скачать», если игра есть в подключённых источниках;
- скриншоты геймплея, системные требования и вес из Steam (кэш `catalog_covers/details/`);
- протокол `hydralauncher://run?shop=steam&objectId=<id>` и `hydralauncher://install-source?urls=...`;
- библиотека, загрузки (`libtorrent 2.0.9`), Big Picture, коллекции, избранное, экспорт/импорт;
- кэш ответов API Hydra в `hydra_cache/`.

Такой клиент уже работает на Windows 7 SP1 x64 и автоматически получает актуальные данные Hydra через API.

## 3. Этап 1 — форк Hydra 4.4.3 на Electron 22 (средняя сложность)

Цель: запустить официальный интерфейс Hydra 4.x на Windows 7.

Что нужно сделать в отдельной ветке-порте (например, `win7/electron22`) поверх исходников из `upstream`:

1. Зафиксировать upstream-тег `v4.4.3` (последний Electron-релиз; текущий `upstream` — уже 5.x, поэтому для этапа 1 брать тег `v4.4.3`).
2. Понизить Electron до **22.3.27** (последний с Windows 7) и зафиксировать совместимые версии `electron-builder`/`electron-vite`; `electronDownload.mirror` оставить.
3. Заменить `WebContentsView` (появился в Electron 30) на `BrowserView`/`WebContentsView`-шим в `src/main/services/window-manager.ts` (используется для окна авторизации и встроенных представлений).
4. Понизить зависимости, несовместимые с Node 16.17: `sharp` 0.35 → 0.32/0.33, `file-type` 21 → 16/17, `uuid` 14 → 9/10, `tar` 7 → 6 и т.п. — по фактическим ошибкам запуска.
5. Пересобрать нативные модули под ABI Electron 22 (Node 16): `classic-level`, Rust-аддон `hydra-native`, торрент-мост; проверить, что DLL не требуют API Windows 8+.
6. Добавить полифилы для Chromium 108 в рендерер (`Array.prototype.toSorted/toReversed/toSpliced`, `Object.groupBy`, `Promise.withResolvers`, CSS-фолбэки) либо транспилировать сборку Vite в `es2020`.
7. Проверить `electron-updater`/автообновление: на Windows 7 обновления должны вести на релизы этого репозитория, а не на Electron 41-сборки официального Hydra.
8. Собрать `Hydra-4.4.3-win7-portable.exe`/установщик, протестировать на чистой Windows 7 SP1 x64: запуск, вход, каталог, Sources, загрузки, запуск игры.
9. Отключить/заменить функции, требующие Windows 10+ (оверлей, часть хуков достижений), с понятными сообщениями.

Ожидаемые ограничения: размер 200+ МБ, часть функций может не работать на Windows 7; это отдельная экспериментальная сборка, а не замена `win7-client`.

## 4. Этап 2 — Hydra Neo 5.x на Windows 7 (высокая сложность)

Цель: собрать актуальный Rust/GPUI Hydra под Windows 7:

1. Установить Rust nightly + MSVC Build Tools, добавить цель `x86_64-win7-windows-msvc` и `-Z build-std`.
2. Проверить/заменить GPU-рендер GPUI/wgpu на доступный в Windows 7 бэкенд (DX11/Direct2D или программный рендер); это основная блокирующая задача.
3. Пересобрать FFmpeg и системные зависимости с поддержкой Windows 7; проверить `hydra-torrent` и оверлеи.
4. Отключить/адаптировать функции, завязанные на современные API (WebView2, taskbar, capture).
5. Прогонять изменения на каждом новом теге из ветки `upstream`.

До завершения этого этапа ветка `upstream` служит источником актуального кода и отслеживает все релизы Hydra.

## 5. Политика обновлений

- `upstream` обновляется автоматически workflow `Sync upstream Hydra` (каждые 4 часа + вручную) и всегда содержит исходники последнего релиза `hydralauncher/hydra` + `UPSTREAM.txt`.
- `upstream.json` в `main` хранит тег, дату, коммит и ссылку на релиз.
- Порт-ветки (этапы 1–2) перебазируются/патчатся поверх соответствующего тега из `upstream`.
- `win7-client/` не требует пересборки при обновлениях Hydra: он использует публичный API и подхватывает новые данные сразу.

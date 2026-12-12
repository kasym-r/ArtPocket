# План ArtPocket

Демо: понедельник 14.12, утро. Всего **10 промптов**: 5 у студента A, 5 у студента B.
Сначала A делает данные и логику, потом B делает экраны, в конце A собирает релиз.

Требования и файлы: [REQUIREMENTS_MAP.md](REQUIREMENTS_MAP.md). Сценарий показа: [DEMO.md](DEMO.md).

| Шаг | Кто | Когда | Что получится | Требования |
|---|---|---|---|---|
| A1 | A | Сб 14:00 | API и база данных | 10, 12 |
| A2 | A | Сб 15:45 | Репозитории и DI | 10, 11, 12 + offline-first |
| A3 | A | Сб 18:15 | Миграция и фоновая задача | 12, 13 + миграция, периодическая задача |
| A4 | A | Сб 19:45 | Логика всех экранов | 7, 9 + поиск с debounce |
| PR 1 | B проверяет | Сб 21:30 | `data` → `main` | |
| B1 | B | Сб 22:15 | Тема и навигация | 3, 6, 8 |
| B2 | B | Вс 09:00 | Лента Discover | 1, 2, 5, 9 |
| B3 | B | Вс 12:00 | Картина и коллекции | 1, 2, 3, 8, 9, 12 |
| B4 | B | Вс 15:00 | Поиск и настройки | 1, 2, 3, 9, 12, 13 |
| B5 | B | Вс 16:30 | Анимации и UI-тесты | 4, 5, 9 |
| PR 2 | A проверяет | Вс 18:30 | `ui` → `main` | |
| A5 | A и B | Вс 19:00 | Интеграционный тест, APK, README | 8, 11 + тест, релиз |
| Репетиция | A и B | Вс 22:00, Пн 07:30 | Два прогона DEMO.md | все |

## Как работать

1. Перейти на свою ветку: `git switch data` или `git switch ui`.
2. Запустить `claude`, включить plan mode (**Shift+Tab**), вставить промпт, прочитать план, одобрить.
3. Проверить результат по пункту «Проверка».
4. Самому сделать коммиты из пункта «Коммиты» и `git push`.
5. Прочитать код и ответить вслух на вопрос преподавателя. Потом `/clear`.

Каждый коммитит со своего аккаунта.

## Git: ветки и коммиты

**Новая ветка для каждого коммита не нужна.** Ветка — это большая часть работы, коммит — маленький готовый кусок внутри неё. У нас всего 3 рабочие ветки:

| Ветка | Кто | Шаги | Создать | Куда вливаем |
|---|---|---|---|---|
| `data` | A | A1-A4 | из `main`, перед A1 | PR 1 → `main` |
| `ui` | B | B1-B5 | из `main`, после PR 1 | PR 2 → `main` |
| `release` | A и B | A5 | из `main`, после PR 2 | PR 3 → `main` |

**После каждого промпта:**
1. Claude заканчивает работу, но **не коммитит**.
2. Ты проверяешь результат и смотришь `git status`: какие файлы изменились, нет ли `key.properties` и `*.jks`.
3. Копируешь команды из пункта «Коммиты» этого шага. Первый `git add` берёт часть файлов, последний `git add -A` — всё остальное.
4. Проверяешь: `git log --oneline -3` и `git status` (должно быть чисто).

Если `git add` пишет `did not match any files` или `no matches found`, файл называется иначе: посмотри имя в `git status` и исправь команду.

**Все коммиты по порядку:**

| Шаг | Ветка | Название коммита |
|---|---|---|
| До A1 | `main` | `docs: add plan, requirements map and demo script` (уже сделан) |
|  |  | `docs: add git workflow to plan` |
| A1 | `data` | `feat(api): add typed art institute client` |
|  |  | `feat(db): add drift schema v1 and models` |
| A2 | `data` | `feat(data): add offline-first artwork repository` |
|  |  | `feat(data): add collections, settings and di graph` |
| A3 | `data` | `feat(db): add notes with tested v2 migration` |
|  |  | `feat(background): add daily artwork task` |
| A4 | `data` | `feat(state): add discover, artwork and search notifiers` |
|  |  | `feat(state): add collections and settings notifiers` |
| B1 | `ui` | `feat(theme): add light, dark and artwork themes` |
|  |  | `feat(nav): add tabs, routes and lifecycle handling` |
| B2 | `ui` | `feat(ui): add artwork cards and state views` |
|  |  | `feat(discover): add offline-ready feed` |
| B3 | `ui` | `feat(artwork): add tinted detail page` |
|  |  | `feat(collections): add collections, form and notes` |
| B4 | `ui` | `feat(search): add live search screen` |
|  |  | `feat(settings): add theme, daily task and permission` |
| B5 | `ui` | `feat(ui): add hero, tint and save animations` |
|  |  | `test(ui): cover accessibility` |
| A5 | `release` | `test: add integration test` |
|  |  | `build: add release signing and icon` |
|  |  | `docs: complete readme and demo` |

Название: `тип(часть): что сделали`. Типы: `feat` — новая функция, `test` — тесты, `docs` — документы, `build` — сборка, `fix` — исправление ошибки.

**Как сделать PR:** отправить ветку (`git push`), на GitHub нажать **Compare & pull request**, выбрать `main`. Второй студент проверяет и нажимает **Create a merge commit**.

**Нашли ошибку:**
- PR ещё не влит: обычный коммит в той же ветке, например `fix(search): keep results after error`.
- PR уже влит: маленькая ветка из `main`, например `git switch -c fix/search-error`, потом PR.

**Нельзя:** писать код прямо в `main`, делать `git push --force`, менять даты коммитов.

**Перед A1** (A, вручную):
```bash
git add CLAUDE.md docs
git commit -m "docs: add git workflow to plan"
git push
git switch -c data && git push -u origin data
```

**Пока A работает**, B не трогает `lib/`: готовит эмулятор (Android 13+), смотрит дизайн, читает коммиты A. **Пока B работает**, A проверяет экраны на эмуляторе и репетирует демо.

---

# Студент A: данные и логика (ветка `data`)

## A1. API и база данных

```
Read CLAUDE.md, docs/PLAN.md and docs/REQUIREMENTS_MAP.md. Do step A1 only, using the file paths from the map.
1. Add all packages from CLAUDE.md "Stack" (flutter_riverpod ^2.6.1, flutter_local_notifications ^19.4.2) and make build_runner work. Android: INTERNET and POST_NOTIFICATIONS permissions in the main manifest, label "ArtPocket", core library desugaring.
2. Retrofit ArtApi for https://api.artic.edu/api/v1/: artworks list, artwork by id, search. Typed nullable DTOs for id, title, artist_display, date_display, image_id, description, medium_display, thumbnail, color. Dio with timeouts and header AIC-User-Agent "ArtPocket (student project)".
3. Drift schema version 1: artworks (with nullable feedOrder and pickedAt), collections (name 1-40 chars), collection_items (two foreign keys, cascade delete from collections, composite primary key). Enable foreign keys. Share the database across isolates. No note column yet.
4. Immutable models Artwork, Collection, CollectionEntry without drift imports.
5. test/helpers/fakes.dart with FakeArtApi and memoryDatabase(). Tests for JSON parsing and the database.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test` проходит.

**Коммиты** (делаешь сам, после проверки):
```bash
git add pubspec.yaml pubspec.lock android lib/data/api test/unit/artwork_dto_test.dart
git commit -m "feat(api): add typed art institute client"
git add -A
git commit -m "feat(db): add drift schema v1 and models"
git push
```

**Что объяснить:**
- Retrofit генерирует HTTP-код по интерфейсу, а dio выполняет запросы.
- DTO повторяет JSON. Модель `Artwork` используется в приложении.
- В базе три таблицы: картины, коллекции и связь между ними.
- Связь «многие ко многим»: картина может быть в нескольких коллекциях.
- При удалении коллекции удаляются только связи, а картины остаются.

**Вопрос:** *Что будет, если API вернёт null?* Поля в DTO nullable, поэтому приложение не упадёт. Картины без изображения мы пропускаем.

## A2. Репозитории и DI

```
Read CLAUDE.md, docs/PLAN.md and docs/REQUIREMENTS_MAP.md. Do step A2 only, using the file paths from the map.
1. Sealed AppFailure (offline, server, not found, unknown). Repositories convert DioException into it.
2. ArtworkRepository, offline-first: watchFeed, fetchFeedPage (upsert in a transaction, page 1 resets feedOrder, skip artworks without image, never erase pickedAt), watchArtwork, ensureArtwork, search (store results and read them back from drift; offline: LIKE search in the database), watchByArtist, watchRecentPicks, pickDailyArtwork.
3. CollectionRepository: watch collections with item counts and 3 covers, watch one collection, its entries and the collections of an artwork; create, update, delete, add and remove artwork.
4. SettingsRepository: theme mode, daily pick on/off, Wi-Fi only, permission asked.
5. lib/di/providers.dart as the dependency graph.
Test with FakeArtApi and memoryDatabase(): no duplicates after refresh, cached data survives a failed refresh, offline search, live collection counts, settings are saved.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test` проходит.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/data/app_failure.dart lib/data/repositories/artwork_* test/unit/artwork_repository_test.dart
git commit -m "feat(data): add offline-first artwork repository"
git add -A
git commit -m "feat(data): add collections, settings and di graph"
git push
```

**Что объяснить:**
- База данных — единственный источник правды. API пишет в неё, экран читает из неё.
- Upsert: вставить запись или обновить, если такой id уже есть.
- Drift через `watch()` сам присылает новые данные после каждой записи.
- Репозиторий получает API и базу через конструктор. Это и есть DI.
- Ошибки dio превращаются в наш тип `AppFailure`.

**Вопрос:** *Что будет в авиарежиме?* Запрос не пройдёт, но лента останется на экране, потому что она читается из базы.

## A3. Миграция и фоновая задача

```
Read CLAUDE.md, docs/PLAN.md and docs/REQUIREMENTS_MAP.md. Do step A3 only, using the file paths from the map.
1. Schema version 2: nullable note in collection_items, onUpgrade step, updateNote in CollectionRepository. The test creates a real v1 database with raw SQL, opens it as v2 and checks that old rows survive and a note can be saved.
2. WorkManager: the callback opens its own API and database, calls runDailyPick (pickDailyArtwork + notification) and asks for a retry when offline. DailyPickScheduler: every 24 hours, network or Wi-Fi-only constraint, cancel, runNow.
3. NotificationService: Android 13+ permission, notification with the artwork picture, text only as fallback.
4. Initialise everything in main.dart. Test runDailyPick with fakes.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test` проходит. Уведомление проверим в шаге B4.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/data test/unit/migration_test.dart
git commit -m "feat(db): add notes with tested v2 migration"
git add -A
git commit -m "feat(background): add daily artwork task"
git push
```

**Что объяснить:**
- `schemaVersion` — версия структуры базы. `onUpgrade` обновляет старую базу.
- Новая колонка nullable, поэтому старые данные не ломаются.
- WorkManager запускает задачу, даже когда приложение закрыто.
- Задача работает в отдельном isolate, поэтому сама создаёт базу и API.
- Constraints: задача ждёт интернет или Wi-Fi.

**Вопрос:** *Задача запускается точно в одно время?* Нет. Android сам выбирает момент, чтобы экономить батарею.

## A4. Логика экранов

```
Read CLAUDE.md, docs/PLAN.md and docs/REQUIREMENTS_MAP.md. Do step A4 only, using the file paths from the map. Notifiers only, no widgets.
1. DiscoverNotifier with a sealed state (loading, error, empty, data): refresh, loadMore, retry, refreshIfStale after 5 minutes. A failed refresh keeps the old items. ArtworkNotifier by id.
2. SearchNotifier with a sealed state: 400 ms debounce, keeps previous results while loading, ignores late responses, pause and resume.
3. CollectionsController: name validation ("Enter a name", max 40), save, delete, membership, notes.
4. SettingsNotifier: theme, daily pick (schedule or cancel), Wi-Fi only (reschedule), run now, notification permission.
Unit tests for every notifier; mocktail for the scheduler and notifications.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test` и `flutter analyze` без ошибок. Открыть **PR 1**.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/ui/discover lib/ui/artwork lib/ui/search test/unit/{discover,artwork,search}_notifier_test.dart
git commit -m "feat(state): add discover, artwork and search notifiers"
git add -A
git commit -m "feat(state): add collections and settings notifiers"
git push
```

**Что объяснить:**
- Notifier хранит состояние экрана и логику. Виджет только рисует.
- Sealed class: экран всегда ровно в одном состоянии, и компилятор проверяет все случаи.
- Debounce: ждём 400 мс после последней буквы, потом делаем один запрос.
- У запроса есть номер, поэтому старый ответ не заменит новый.
- Проверка формы находится в контроллере, её легко тестировать.

**Вопрос:** *Почему логика не в виджете?* Её можно тестировать без экрана, и состояние не теряется при повороте.

## PR 1

B запускает `flutter analyze` и `flutter test`, задаёт A минимум 2 вопроса по коду и вливает PR. Потом B:
```bash
git switch main && git pull && git switch -c ui && git push -u origin ui
```

---

# Студент B: интерфейс (ветка `ui`)

## B1. Тема и навигация

```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md and design/DESIGN.md. Do step B1 only, using the file paths from the map.
1. Register the bundled fonts. Material 3 light and dark themes with the exact DESIGN.md colours; spacing, radii and durations as constants; 48 dp tap targets. AppTheme.forArtwork builds a ColorScheme.fromSeed from the artwork colour. Test the text contrast.
2. app.dart with the saved theme mode instead of the counter app.
3. go_router with StatefulShellRoute.indexedStack: Discover, Search, Collections, Settings; routes artwork/:id and collections/:id; the floating pill bar from design/reference/discover.html. Placeholder screens. Back from another tab returns to Discover.
4. AppLifecycleListener in the shell: on pause stop the search timer, on resume refresh stale data. Widget test for tabs and lifecycle.
Do not commit. I will commit myself.
```

**Проверка:** вкладки работают, тема меняется вместе с темой телефона, после поворота открыта та же вкладка.

**Коммиты** (делаешь сам, после проверки):
```bash
git add pubspec.yaml lib/app.dart lib/ui/theme test/unit/app_theme_test.dart
git commit -m "feat(theme): add light, dark and artwork themes"
git add -A
git commit -m "feat(nav): add tabs, routes and lifecycle handling"
git push
```

**Что объяснить:**
- Все цвета берутся из темы, на экранах нет цветов в коде.
- `ColorScheme.fromSeed` строит палитру из одного цвета картины.
- У каждой вкладки своя история переходов.
- `artwork/:id` — маршрут с аргументом.
- `AppLifecycleListener` сообщает, что приложение свернули или открыли.

**Вопрос:** *Что происходит при повороте?* Виджеты строятся заново под новый размер, а состояние остаётся в Notifier.

## B2. Лента Discover

```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md, design/screens/Discover.png and design/reference/discover*.html. Do step B2 only, using the file paths from the map.
1. Shared widgets: cached artwork image with lqip placeholder and error image (pass artApiHeaders from lib/data/api/api_headers.dart as httpHeaders, otherwise the image server answers 403), artwork card and row, skeletons, ErrorView with "Try again", EmptyView, OfflinePill, friendly text for each AppFailure. Semantics labels everywhere.
2. DiscoverScreen with an exhaustive switch over the state: carousel of recent daily picks, topic chips that open Search, lazy masonry grid, pull to refresh, load more, offline message.
Widget tests: "Try again" loads data; offline with cached items still shows the feed.
Do not commit. I will commit myself.
```

**Проверка:** открыть ленту, включить авиарежим, перезапустить: лента на месте.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/ui/widgets test/widget/shared_widgets_test.dart
git commit -m "feat(ui): add artwork cards and state views"
git add -A
git commit -m "feat(discover): add offline-ready feed"
git push
```

**Что объяснить:**
- Сетка ленивая: создаются только карточки рядом с экраном.
- Лента читается из базы, а не прямо из ответа API.
- Картинки сохраняются на диск через `cached_network_image`.
- `lqip` — маленькое превью, пока грузится картинка.
- Четыре состояния: загрузка, ошибка с повтором, пусто, данные.

**Вопрос:** *Как доказать, что данные из базы?* Включить авиарежим и перезапустить: лента всё равно видна.

## B3. Картина и коллекции

```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md, design/screens/ (Detail, Collections) and design/reference/ (artwork_detail, full_screen_viewer, collection, new_collection). Do step B3 only, using the file paths from the map.
1. ArtworkScreen by id: image, artist, title, date, medium, description, "Add to collection", "More by" row, AnimatedTheme with the artwork colour, full-screen zoom viewer. Loading, error and not-found states.
2. CollectionsScreen and CollectionDetailScreen: live counts, notes, edit, delete with confirmation, empty state.
3. One form sheet to create and edit a collection, with validation from CollectionsController. Sheet with checkboxes to add an artwork. Connect all Save buttons.
Widget tests: artwork page content; an empty name shows "Enter a name".
Do not commit. I will commit myself.
```

**Проверка:** сохранить картину: закладка и счётчик меняются сразу, без обновления.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/ui/artwork test/widget/artwork_screen_test.dart
git commit -m "feat(artwork): add tinted detail page"
git add -A
git commit -m "feat(collections): add collections, form and notes"
git push
```

**Что объяснить:**
- Экран получает id из маршрута и загружает картину через Notifier.
- Цвет страницы приходит из API и становится темой.
- Одна форма для создания и редактирования.
- Счётчик обновляет поток drift, а не кнопка.
- `TextEditingController` создаётся в `initState` и закрывается в `dispose`.

**Вопрос:** *Покажите, как база обновляет экран.* Добавляем картину в коллекцию, и счётчик меняется сам: экран следит за запросом через `watch()`.

## B4. Поиск и настройки

```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md, design/screens/ (Search, Settings) and design/reference/ (search, settings, notification). Do step B4 only, using the file paths from the map.
1. SearchScreen: field with clear button, suggestion chips, thin progress bar over the previous results, lazy results, empty and error states. No timer in the widget.
2. SettingsScreen: System/Light/Dark, "Daily artwork", "Only on Wi-Fi", "Run now", "Notifications".
3. Our own notification permission sheet once on first launch, then the Android dialog. The app works without the permission.
Do not commit. I will commit myself.
```

**Проверка:** «Run now» показывает уведомление с картиной. Тёмная тема сохраняется после перезапуска.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib/ui/search
git commit -m "feat(search): add live search screen"
git add -A
git commit -m "feat(settings): add theme, daily task and permission"
git push
```

**Что объяснить:**
- Поле передаёт текст в Notifier, а debounce находится там.
- Пока идёт запрос, старые результаты остаются на экране.
- Настройки лежат в `shared_preferences`, потому что это простые значения.
- Выключатель отменяет задачу WorkManager.
- На Android 13+ уведомления требуют разрешения пользователя.

**Вопрос:** *Что, если пользователь запретит уведомления?* Картина дня всё равно сохранится в базе и появится в Discover.

## B5. Анимации и UI-тесты

```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md and "Motion" in design/DESIGN.md. Do step B5 only, using the file paths from the map.
1. Animations without bounce or loops: Hero from card to detail (unique tag per source), AnimatedTheme fade to the artwork colour, save icon with AnimationController. Respect MediaQuery.disableAnimations.
2. Widget test for the save button. Accessibility tests for all main screens in light and dark: tap target size, labels, contrast, text scale 1.5.
3. Fix every problem the tests find.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test` и `flutter analyze` без ошибок. Открыть **PR 2**.

**Коммиты** (делаешь сам, после проверки):
```bash
git add lib
git commit -m "feat(ui): add hero, tint and save animations"
git add -A
git commit -m "test(ui): cover accessibility"
git push
```

**Что объяснить:**
- `Hero` плавно переносит картину с карточки на страницу.
- `AnimatedTheme` анимируется сам, а `AnimationController` запускаем мы.
- Если в Android выключены анимации, приложение их не показывает.
- Semantics — подписи, которые читает TalkBack.
- Widget-тест проверяет экран без телефона и без интернета.

**Вопрос:** *Почему в тестах fake API?* Тест быстрый, всегда даёт один результат, и можно специально вызвать ошибку.

## PR 2

A проверяет все экраны: светлая и тёмная тема, поворот, авиарежим. Задаёт B минимум 2 вопроса и вливает PR.

---

# Финал: A5 (A запускает, B рядом)

```bash
git switch main && git pull && git switch -c release && git push -u origin release
```
```
Read CLAUDE.md, docs/PLAN.md, docs/REQUIREMENTS_MAP.md and docs/DEMO.md. Do step A5 only.
1. integration_test/app_flow_test.dart with FakeArtApi and memoryDatabase(): Discover, artwork, new collection, Collections tab, collection detail, back.
2. Release signing from android/key.properties (never commit it). Give me the keytool command; I type the passwords myself. Generate launcher icons and build the release APK.
3. Check every path in REQUIREMENTS_MAP.md and set the real status; report gaps honestly.
4. README.md in Russian: what the app does, Flutter track and why, light and dark screenshots (tell me which to take), setup, API, requirements table, extra credit, tests, the real project timeline from git log.
5. Update the code samples and their explanations in DEMO.md to match the real files.
Do not commit. I will commit myself.
```

**Проверка:** `flutter test integration_test` проходит на эмуляторе. Release APK установлен, в нём работают лента и уведомление. Открыть **PR 3**, B проверяет и вливает.

**Коммиты** (делаешь сам, после проверки):
```bash
git add integration_test
git commit -m "test: add integration test"
git add android pubspec.yaml pubspec.lock
git commit -m "build: add release signing and icon"
git add -A
git commit -m "docs: complete readme and demo"
git push
```

**Что объяснить:**
- Unit-тест проверяет класс, widget-тест — экран, интеграционный — всё приложение.
- Подпись APK доказывает, что обновление от того же автора.
- Ключ и пароли не хранятся в Git.
- Release быстрее debug, потому что код скомпилирован заранее.
- Таблица в README показывает файл и тест для каждого требования.

**Вопрос:** *Почему все коммиты сделаны за выходные?* Мы начали поздно. История настоящая, и в README это написано.

---

## Важно

- **Бонусы:** спросить преподавателя, дают ли баллы первые 2 бонуса пары. Если нет, шесть бонусов дадут +8. Тогда для +10 нужен седьмой: список и картина рядом на экране шире 600 dp. Делаем его, только если всё остальное готово к 21:30 воскресенья.
- **Git:** правило «2 недели» выполнить нельзя, часть баллов можно потерять. Будет около 22 настоящих коммитов. Даты не подделываем.
- **Если не успеваем:** убрать просмотр на весь экран и ряд «More by». Не убирать офлайн, тесты, фоновую задачу и репетицию.
- **После 22:00 воскресенья** новый код не пишем.

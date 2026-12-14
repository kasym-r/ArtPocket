<div align="center">

<img src="design/reference/app_icon.svg" width="88" alt="Иконка ArtPocket">

# ArtPocket

**Карманная галерея: картины Чикагского института искусств в вашем телефоне**

![Flutter](https://img.shields.io/badge/Flutter-3.50-101418?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-101418?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-101418?logo=android&logoColor=white)

<br>

<img src="docs/screenshots/discover_light.jpg" width="230" alt="Discover, светлая тема">
&nbsp;&nbsp;
<img src="docs/screenshots/artwork_light.jpg" width="230" alt="Страница картины, светлая тема">
&nbsp;&nbsp;
<img src="docs/screenshots/collections_light.jpg" width="230" alt="Коллекции, светлая тема">

<br>

<img src="docs/screenshots/discover_dark.jpg" width="230" alt="Discover, тёмная тема">
&nbsp;&nbsp;
<img src="docs/screenshots/artwork_dark.jpg" width="230" alt="Страница картины, тёмная тема">
&nbsp;&nbsp;
<img src="docs/screenshots/collections_dark.jpg" width="230" alt="Коллекции, тёмная тема">

<sub>Discover, страница картины и коллекции в светлой и тёмной теме. Снято на Android-телефоне.</sub>

</div>

## Возможности

- **Discover.** Картина дня и лента работ из музея.
- **Страница картины.** Оформлена в главном цвете самой картины.
- **Поиск.** По художнику, названию или теме.
- **Коллекции.** Свои подборки с заметками к картинам.
- **Картина дня.** Раз в день приходит уведомление с новой работой.
- **Офлайн.** Всё, что уже загружено, хранится в локальной базе.

## Почему Flutter

Мы выбрали трек **Flutter (Dart)**: на нём шли занятия, и один язык закрывает интерфейс, данные и тесты. Material 3 даёт светлую и тёмную тему, а тесты экранов работают без телефона. Минус: для функций Android, например WorkManager, нужны плагины.

## Как это устроено

```mermaid
flowchart LR
    API[Art Institute API] --> R[Repository]
    R --> DB[(База drift)]
    DB -->|Stream| N[Notifier]
    N --> UI[Экран]
```

База — единственный источник данных. Сеть только пополняет её, а экраны следят за базой. Поэтому без интернета приложение показывает то, что уже сохранено.

| Задача | Решение |
|---|---|
| Состояние и DI | Riverpod |
| Навигация | go_router |
| Сеть | dio, retrofit |
| База данных | drift (SQLite) |
| Фоновая задача | WorkManager |
| Тесты | flutter_test, mocktail |

```
lib/
  data/         API, база, модели, репозитории
  background/   задача «картина дня» и уведомления
  di/           граф зависимостей
  ui/           экраны и их логика
```

## API

[Art Institute of Chicago API](https://api.artic.edu/docs/), ключ не нужен.

| Запрос | Зачем |
|---|---|
| `GET /artworks/search?query[term][is_boosted]=true` | Лента и картина дня: избранное музея |
| `GET /artworks/{id}` | Одна картина |
| `GET /artworks/search` | Поиск |

Картинки приходят с IIIF-сервера музея. Он требует заголовок `AIC-User-Agent`, поэтому приложение всегда его отправляет.

## Запуск

Нужны Flutter 3.50 и Android-телефон или эмулятор.

```bash
git clone https://github.com/kasym-r/ArtPocket.git
cd ArtPocket
flutter pub get
flutter run
```

<details>
<summary>Release APK</summary>

```bash
flutter build apk --release
```

Для своей подписи нужен файл `android/key.properties` с полями `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Его нет в Git. Без него APK подписывается debug-ключом.

</details>

## Тесты

| Тесты | Что проверяют | Команда |
|---|---|---|
| Unit: 82 | Репозитории, notifiers, миграцию базы | `flutter test test/unit` |
| Widget: 63 | Экраны, темы, доступность | `flutter test test/widget` |
| Интеграционный: 1 | Путь через 4 экрана | `flutter test integration_test` |

Тесты не обращаются к настоящему API. `flutter analyze` показывает 0 проблем.

## Требования

Номера как в задании: строк 4 и 5 в нём нет.

| # | Требование | Главный файл |
|---|---|---|
| 1 | 4+ экрана, форма | [collection_form_sheet.dart](lib/ui/collections/widgets/collection_form_sheet.dart) |
| 2 | Ленивый список, кэш картинок | [artwork_grid.dart](lib/ui/discover/widgets/artwork_grid.dart), [artwork_image.dart](lib/ui/widgets/artwork_image.dart) |
| 3 | Material 3, светлая и тёмная тема | [app_theme.dart](lib/ui/theme/app_theme.dart) |
| 6 | Поворот, фон и возврат | [app_shell.dart](lib/ui/shell/app_shell.dart) |
| 7 | Логика в Notifier | [discover_notifier.dart](lib/ui/discover/discover_notifier.dart) |
| 8 | Вкладки, `artwork/:id`, «Назад» | [router.dart](lib/di/router.dart) |
| 9 | Загрузка, ошибка, пусто, данные | [discover_state.dart](lib/ui/discover/discover_state.dart), [state_views.dart](lib/ui/widgets/state_views.dart) |
| 10 | Retrofit, типизированный JSON | [art_api.dart](lib/data/api/art_api.dart), [artwork_dto.dart](lib/data/api/artwork_dto.dart) |
| 11 | Репозитории и DI | [artwork_repository.dart](lib/data/repositories/artwork_repository.dart), [providers.dart](lib/di/providers.dart) |
| 12 | База, живой запрос, настройка, офлайн | [tables.dart](lib/data/db/tables.dart), [collection_repository.dart](lib/data/repositories/collection_repository.dart), [settings_repository.dart](lib/data/repositories/settings_repository.dart) |
| 13 | WorkManager, уведомление, разрешение | [callback_dispatcher.dart](lib/background/callback_dispatcher.dart), [notification_permission_sheet.dart](lib/ui/settings/notification_permission_sheet.dart) |

Анимация: [artwork_hero.dart](lib/ui/widgets/artwork_hero.dart), [save_button.dart](lib/ui/widgets/save_button.dart). Доступность: [accessibility_test.dart](test/widget/accessibility_test.dart). Все файлы и проверки есть в [карте требований](docs/REQUIREMENTS_MAP.md).

## Бонусы

| Функция | Где смотреть |
|---|---|
| Offline-first | [artwork_repository.dart](lib/data/repositories/artwork_repository.dart) |
| Периодическая задача с условиями и отменой | [daily_pick_scheduler.dart](lib/background/daily_pick_scheduler.dart) |
| Поиск с debounce | [search_notifier.dart](lib/ui/search/search_notifier.dart) |
| Миграция базы v1 → v2 | [migration_test.dart](test/unit/migration_test.dart) |
| Интеграционный тест | [app_flow_test.dart](integration_test/app_flow_test.dart) |
| Подписанный release APK с именем и иконкой | [build.gradle.kts](android/app/build.gradle.kts) |

## Как шла работа

Требование «коммиты в течение двух недель» **не выполнено**: мы начали поздно. Даты взяты из `git log`, историю мы не меняли.

| Дата | Что сделано |
|---|---|
| 12.12.2026, 12:50-14:17 | Проект, дизайн, план |
| 12.12.2026, 14:33-14:56 | Данные, фоновая задача, логика экранов (PR 1) |
| 12.12.2026, 15:03-18:51 | README, темы, навигация, экраны, анимации (PR 2) |
| 12.12.2026, с 19:54 | Иконка, интеграционный тест, подпись, документы |

## Документы

- [План работы](docs/PLAN.md)
- [Требования и где они выполнены](docs/REQUIREMENTS_MAP.md)
- [Сценарий демо](docs/DEMO.md)
- [Дизайн](design/DESIGN.md)

<div align="center">
<br>
<sub>Данные и изображения: <a href="https://api.artic.edu/docs/">Art Institute of Chicago API</a></sub>
</div>

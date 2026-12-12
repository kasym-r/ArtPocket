# Карта требований

Какой файл выполняет требование и какой тест это доказывает. Каждый шаг обновляет свои строки, в шаге A5 таблицы копируются в README.

Статус: **planned** — файла ещё нет, **done** — файл есть и проверка проходит.

Короткие пути: `data/` = `lib/data/`, `ui/` = `lib/ui/`, `di/` = `lib/di/`, `background/` = `lib/background/`. Тесты лежат в `test/`.

## Основные требования

| # | Требование | Файлы | Проверка | Шаги | Статус |
|---|---|---|---|---|---|
| 1 | 4+ экрана: лента, детали, форма | `ui/discover/discover_screen.dart`, `ui/artwork/artwork_screen.dart`, `ui/search/search_screen.dart`, `ui/collections/collections_screen.dart`, `ui/collections/collection_detail_screen.dart`, `ui/collections/widgets/collection_form_sheet.dart`, `ui/settings/settings_screen.dart` | `widget/discover_screen_test.dart`, `widget/artwork_screen_test.dart`, `widget/collection_form_test.dart` | B2-B4 | done |
| 2 | Ленивый список с реальными данными, кэш картинок | `ui/discover/widgets/artwork_grid.dart`, `ui/search/widgets/search_results.dart`, `ui/widgets/artwork_image.dart` | `widget/discover_screen_test.dart`, `widget/shared_widgets_test.dart` | B2-B4 | done |
| 3 | Material 3, свои цвета, светлая и тёмная тема | `ui/theme/app_colors.dart`, `ui/theme/app_theme.dart` | `unit/app_theme_test.dart` | B1, B3, B4 | done |
| 4* | Анимация | `ui/widgets/artwork_hero.dart`, `ui/widgets/save_button.dart`, `ui/artwork/artwork_screen.dart` | `widget/save_button_test.dart`; Hero: вручную, шаг 3 демо | B3, B5 | done (Hero с уникальным тегом, `AnimatedTheme`, закладка на `AnimationController`, всё учитывает `disableAnimations`; тесты `widget/save_button_test.dart` и `widget/artwork_hero_test.dart`; Hero глазами: шаг 3 демо) |
| 5* | Доступность: подписи, 48 dp, контраст, крупный текст | `ui/widgets/artwork_image.dart`, `ui/shell/pill_nav_bar.dart`, `ui/theme/app_theme.dart` | `widget/accessibility_test.dart` | B1, B2, B5 | done (`widget/accessibility_test.dart`: 6 экранов × светлая/тёмная × текст 1.0/1.5, 48 dp, подписи, контраст WCAG AA; найдены и исправлены контраст чипов и переполнение панели вкладок) |
| 6 | Состояние при повороте, реакция на фон и возврат | `ui/shell/app_shell.dart`, `ui/discover/discover_notifier.dart`, `ui/search/search_notifier.dart` | `widget/app_shell_test.dart`; поворот: вручную, шаг 7 демо | A4, B1 | done |
| 7 | Логика в Notifier, не в UI | `ui/discover/discover_notifier.dart`, `ui/artwork/artwork_notifier.dart`, `ui/search/search_notifier.dart`, `ui/collections/collections_controller.dart`, `ui/settings/settings_notifier.dart` | `unit/discover_notifier_test.dart`, `unit/artwork_notifier_test.dart`, `unit/search_notifier_test.dart`, `unit/collections_controller_test.dart`, `unit/settings_notifier_test.dart` | A4 | done |
| 8 | Вкладки, маршрут с аргументом (`artwork/:id`), кнопка «Назад» | `di/router.dart`, `ui/shell/app_shell.dart` | `widget/app_shell_test.dart`, `integration_test/app_flow_test.dart` | B1, B3, A5 | done |
| 9 | Загрузка, ошибка с повтором, пусто, данные | `ui/discover/discover_state.dart`, `ui/search/search_state.dart`, `ui/widgets/state_views.dart`, `ui/widgets/skeletons.dart` | `unit/discover_notifier_test.dart`, `widget/discover_screen_test.dart` | A4, B2-B4 | done |
| 10 | REST API в стиле Retrofit, типизированный JSON | `data/api/art_api.dart`, `data/api/artwork_dto.dart`, `data/api/dio_factory.dart` | `unit/artwork_dto_test.dart`, `unit/artwork_repository_test.dart` | A1, A2 | done |
| 11 | Репозитории и внедрение зависимостей | `data/repositories/artwork_repository.dart`, `data/repositories/collection_repository.dart`, `data/repositories/settings_repository.dart`, `di/providers.dart` | `unit/artwork_repository_test.dart`, `integration_test/app_flow_test.dart` | A2 | done |
| 12 | База с 2+ таблицами, живой запрос, настройка, лента офлайн | `data/db/tables.dart`, `data/db/app_database.dart`, `data/repositories/collection_repository.dart`, `data/repositories/settings_repository.dart` | `unit/app_database_test.dart`, `unit/collection_repository_test.dart`, `unit/settings_repository_test.dart`, `unit/artwork_repository_test.dart` | A1-A3, B2-B4 | done |
| 13 | WorkManager, уведомление, разрешение Android 13+ | `background/callback_dispatcher.dart`, `background/daily_pick_scheduler.dart`, `background/notification_service.dart`, `ui/settings/notification_permission_sheet.dart` | `unit/daily_pick_task_test.dart`, `unit/settings_notifier_test.dart`; на устройстве: вручную, шаг 9 демо | A3, A4, B4 | done (на устройстве: вручную, шаг 9 демо) |

\* В таблице PDF нет строк 4 и 5. Анимация и доступность оцениваются в разделе «UI and UX».

## Бонусы

До +2 за каждый, максимум +10. Пара обязана сделать минимум 2 (см. «Важно» в PLAN.md).

| Функция | Файлы | Проверка | Шаги | Статус |
|---|---|---|---|---|
| Offline-first: UI читает только базу | `data/repositories/artwork_repository.dart`, `ui/discover/discover_notifier.dart` | `unit/artwork_repository_test.dart`, `widget/discover_screen_test.dart` | A2, B2 | done |
| Периодическая задача с условиями и отменой в настройках | `background/daily_pick_scheduler.dart`, `ui/settings/settings_notifier.dart`, `ui/settings/settings_screen.dart` | `unit/settings_notifier_test.dart` | A3, A4, B4 | done |
| Поиск с debounce, старые результаты остаются | `ui/search/search_notifier.dart`, `ui/search/search_screen.dart` | `unit/search_notifier_test.dart` | A4, B4 | done |
| Миграция базы v1 → v2 | `data/db/app_database.dart`, `ui/collections/widgets/note_sheet.dart` | `unit/migration_test.dart` | A3, B3 | done |
| Интеграционный тест через 4 экрана | `integration_test/app_flow_test.dart` | сам тест | A5 | done (пройден в `flutter-tester`, на Android ещё не запускали) |
| Подписанный APK, имя и иконка | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `flutter_launcher_icons.yaml` | `apksigner verify --print-certs` показывает наш сертификат | A1, A5 | planned (имя, иконка и настройка подписи готовы, APK ещё не собран) |
| Если успеем: список и детали рядом на 600+ dp | `ui/discover/discover_adaptive.dart` | `widget/adaptive_layout_test.dart` | после A5 | not done |

## Качество кода и репозиторий

| Требование | Где | Проверка | Статус |
|---|---|---|---|
| 5+ unit-тестов | `test/unit/` | `flutter test test/unit` | done (78) |
| 3+ UI-теста | `test/widget/` | `flutter test test/widget` | done (63) |
| Статический анализ | `analysis_options.yaml` | `flutter analyze`: 0 проблем | done |
| Нет HTTP и SQL в экранах | `lib/ui/` | `grep -rE "package:(dio\|retrofit\|drift\|shared_preferences)" lib/ui` ничего не находит | done |
| 15+ осмысленных коммитов | История Git | `git log --oneline` | done |
| Коммиты в течение 2 недель | - | **Не выполнено.** Реальные даты в README | not met |
<<<<<<< Updated upstream
| Нет секретов в Git | `android/.gitignore` | `git ls-files \| grep -E "key.properties\|\.jks"` ничего не находит | done |
| Полный README | `README.md` | Чистая копия запускается по инструкции | planned (нет скриншотов светлой и тёмной темы) |
=======
| Нет секретов в Git | `android/.gitignore` | `git ls-files \| grep -E "key.properties\|\.jks"` ничего не находит | done |
| Полный README | `README.md` | Чистая копия запускается по инструкции | planned (скриншоты обеих тем есть, запуск чистой копии ещё не проверен) |
>>>>>>> Stashed changes

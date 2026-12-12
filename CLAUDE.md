# ArtPocket: rules for Claude Code

Flutter (Dart 3) final project for an Android course, built by two students. It is graded on architecture, data, UI, tests and on whether the students can explain the code. Keep code simple enough to explain line by line.

## What the app is
A pocket gallery: browse artworks from the Art Institute of Chicago API (https://api.artic.edu, no key), open an artwork, search, save artworks into personal collections. Works offline from the local database. A WorkManager task picks an "artwork of the day" and shows a notification.

## Design
The visual design is in `design/DESIGN.md` and `design/screens/*.png`. Match it. Key ideas:
- Dark "after hours museum" theme and a light "daytime museum" theme. All colours live in `lib/ui/theme/`; screens never hardcode colours.
- Fonts are bundled in `assets/fonts/`: Newsreader (artwork titles in italic, headings; `Newsreader Display` family for sizes 28+) and Schibsted Grotesk (UI, artist names, buttons). Never use the google_fonts package.
- The artwork detail page is tinted with the artwork's dominant colour (API field `color`, HSL) via `ColorScheme.fromSeed`.
- Image placeholders use the API's `thumbnail.lqip` preview, never spinners or grey boxes.

## Stack (fixed, don't change)
- State + DI: flutter_riverpod 2.x (`Notifier`, `AsyncNotifier`, `StreamProvider`). Not Riverpod 3, no code generation for Riverpod.
- Navigation: go_router with `StatefulShellRoute.indexedStack` (tabs: Discover, Search, Collections, Settings).
- Network: dio + retrofit + json_serializable.
- Database: drift (+ drift_flutter). Schema changes = bump `schemaVersion`, add an `onUpgrade` step, add a test.
- Settings: shared_preferences behind `SettingsRepository`.
- Background: workmanager + flutter_local_notifications.
- Images: cached_network_image. Masonry: flutter_staggered_grid_view.
- Tests: flutter_test, mocktail, integration_test.

## Folder structure
```
lib/
  main.dart, app.dart
  data/api/          retrofit interface + DTOs
  data/db/           drift tables + AppDatabase
  data/repositories/ ArtworkRepository, CollectionRepository, SettingsRepository
  background/        WorkManager callback, scheduler, notifications
  di/                providers.dart (the dependency graph), router.dart
  ui/theme/          colours, text styles, per-artwork theme
  ui/widgets/        shared widgets (image, cards, state views)
  ui/<feature>/      one folder per screen: *_screen.dart + *_notifier.dart
test/helpers/fakes.dart   FakeArtApi, in-memory database
```

## Architecture rules (graded, never break)
1. Files in `lib/ui/` never import dio, retrofit, drift or shared_preferences.
2. Widgets never construct repositories, Dio or the database; they get state from providers in `lib/di/providers.dart`.
3. The database is the single source of truth: the API writes into drift, the UI watches drift streams.
4. Business rules (validation, which repository to call, error handling) live in notifiers, not in `build` methods.
5. Every screen that loads data shows loading, error with retry, empty and data.
6. Interactive widgets have a Semantics label or tooltip; text is at least 12sp; tap targets at least 48dp.

## Working rules
- Work on the step you are given in `docs/PLAN.md`, nothing more. Show a plan first.
- After every step: `dart run build_runner build --delete-conflicting-outputs` (if models/tables changed), `dart format .`, `flutter analyze` (must be 0 issues), `flutter test`. Fix failures before committing.
- Commit in small, meaningful commits (`feat(api): ...`, `test(db): ...`). Never commit secrets (`android/key.properties`, `*.jks`).
- Tests never call the real API: use `test/helpers/fakes.dart`.
- At the end of each step, explain in 5-10 short bullet points what you built and why, so the student can explain it at the exam.

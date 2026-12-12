# ArtPocket: rules for Claude Code

Flutter (Dart 3) final project for an Android course, built by two students. It is graded on architecture, data, UI, tests and on whether the students can explain the code. Keep code simple enough to explain line by line.

## What the app is
A pocket gallery: browse artworks from the Art Institute of Chicago API (https://api.artic.edu, no key), open an artwork, search, save artworks into personal collections. Works offline from the local database. A WorkManager task picks an "artwork of the day" and shows a notification.

## Design
The visual design is in `design/DESIGN.md`, `design/reference/*.html` and `design/screens/*.png`. Match it. Key ideas:
- Dark "after hours museum" theme and a light "daytime museum" theme. All colours live in `lib/ui/theme/`; screens never hardcode colours.
- Fonts are bundled in `assets/fonts/`: Newsreader (artwork titles in italic, headings; `Newsreader Display` family for sizes 28+) and Schibsted Grotesk (UI, artist names, buttons). Never use the google_fonts package.
- The artwork detail page is tinted with the artwork's dominant colour (API field `color`, HSL) via `ColorScheme.fromSeed`.
- Image placeholders use the API's `thumbnail.lqip` preview, never spinners or grey boxes.

## Stack (fixed, don't change)
- State + DI: flutter_riverpod 2.x (`Notifier`, `AsyncNotifier`, `StreamProvider`). Not Riverpod 3, no code generation for Riverpod.
- Material widgets: import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` (deprecated in our Flutter version; go_router uses the new package).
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
  data/models/       immutable app models (no drift, no JSON)
  data/app_failure.dart  sealed typed errors
  data/repositories/ ArtworkRepository, CollectionRepository, SettingsRepository
  background/        WorkManager callback, scheduler, notifications
  di/                providers.dart (the dependency graph), router.dart
  ui/theme/          colours, text styles, per-artwork theme
  ui/widgets/        shared widgets (image, cards, state views)
  ui/shell/          tab shell, bottom bar, lifecycle listener
  ui/<feature>/      one folder per screen: *_screen.dart + *_notifier.dart + *_state.dart, widgets/
test/helpers/fakes.dart   FakeArtApi, in-memory database
test/unit/, test/widget/, integration_test/
```

## Architecture rules (graded, never break)
1. Files in `lib/ui/` never import dio, retrofit, drift or shared_preferences.
2. Widgets never construct repositories, Dio or the database; they get state from providers in `lib/di/providers.dart`.
3. The database is the single source of truth: the API writes into drift, the UI watches drift streams.
4. Business rules (validation, which repository to call, error handling) live in notifiers, not in `build` methods.
5. Every screen that loads data shows loading, error with retry, empty and data.
6. Interactive widgets have a Semantics label or tooltip; text is at least 12sp; tap targets at least 48dp.

## Clean code
- One responsibility per file. Files stay under about 200 lines (generated files excluded).
- Split large widgets into small private widgets, not `_buildX()` methods.
- Meaningful names, no unclear abbreviations.
- No magic numbers: use named constants or the theme (`lib/ui/theme/`).
- `const` constructors wherever possible.
- Immutable models: `final` fields and `copyWith`.
- Sealed classes for screen state, drawn with an exhaustive `switch`.
- Typed errors: repositories throw `AppFailure`; raw exceptions never reach the UI.
- Doc comment on every public repository method.
- No `print`, no commented-out code, no TODOs.
- `flutter analyze` has 0 issues, code is formatted with `dart format`, no secrets in Git.

## Working rules
- Work on the step you are given in `docs/PLAN.md`, nothing more. Show a plan first.
- Phase 1 is branch `data`, phase 2 is branch `ui`, created from `main` after phase 1 is merged.
- After **every** step run, in this order, and fix failures before you finish:
  1. `dart run build_runner build --delete-conflicting-outputs`
  2. `dart format .`
  3. `flutter analyze` (must be 0 issues)
  4. `flutter test`
- Update the step's rows in `docs/REQUIREMENTS_MAP.md`. "done" only when the file exists and its proof passes.
- Never run `git commit` or `git push`. The student commits after each step, using the commands in `docs/PLAN.md`. Never commit secrets (`android/key.properties`, `*.jks`).
- Git honesty: never rewrite, squash or backdate commit history.
- Tests never call the real API: use `test/helpers/fakes.dart`.
- At the end of each step, explain **in Russian**, in 5-10 short bullet points, what you built and why. The demo is in Russian. Keep technical terms in English.
- Language: code, comments, commits and app text in English; explanations, `docs/` and README in Russian.

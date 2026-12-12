# ArtPocket build plan (Sat 12.12 to Mon 14.12)

Two people, two layers, two branches:
- **A (data)**: API, database, repositories, background task, data tests. Branch `data`.
- **B (UI)**: theme, navigation, screens, animations, widget tests. Branch `ui`.

How to run each step in Claude Code:
1. `git checkout <your branch> && git pull origin main` (get the other person's merged work).
2. Start `claude`, press **Shift+Tab** for plan mode, paste the step prompt, read the plan, approve.
3. Run the app and check the result yourself. Then `/clear` before the next step.
4. At checkpoints, open a pull request to `main`; the other person reviews it and merges.

Read every file Claude writes for your steps. At the demo either of you can be asked about any file.

---

## Step 0 (A, with B watching, 30 min)

Do this by hand, not with Claude:
```bash
flutter create --org kg.artpocket --project-name artpocket --platforms android artpocket
cd artpocket
# copy everything from the starter kit into this folder (CLAUDE.md, .claude/, docs/, assets/, design/, flutter_launcher_icons.yaml)
# copy the Stitch export: design/DESIGN.md and design/screens/*.png
git init && git add . && git commit -m "chore: create flutter project with design and rules"
```
Create an empty GitHub repo `artpocket`, push, add B and the professor as collaborators. B clones it.
Then A: `git checkout -b data`, B: `git checkout -b ui`.

---

## Saturday afternoon

### A1. Packages and API
```
Read CLAUDE.md and docs/PLAN.md. Do step A1 only.
Add all packages from CLAUDE.md "Stack" with flutter pub add (dev ones as dev:). Pin flutter_riverpod to ^2.6.1 and flutter_local_notifications to ^19.4.2.
Android: add INTERNET and POST_NOTIFICATIONS permissions to AndroidManifest.xml, set android:label="ArtPocket", and enable core library desugaring in android/app/build.gradle.kts (needed by flutter_local_notifications).
Create the retrofit API in lib/data/api/: GET artworks (page, limit, fields), GET artworks/{id}, GET artworks/search (q, page, limit, fields). Fields: id,title,artist_display,date_display,image_id,description,medium_display,thumbnail,color. Typed json_serializable DTOs, including thumbnail (alt_text, width, height, lqip) and color (h, s, l as num). Add a Dio factory with timeouts and the header AIC-User-Agent: "ArtPocket (student project)".
Create test/helpers/fakes.dart with a FakeArtApi (configurable list, a `fail` flag that throws a DioException) and a DTO builder.
Commit.
```

### A2. Database v1
```
Do step A2 only. Create the drift database in lib/data/db/ with schemaVersion 1:
- artworks: id (PK), title, artist, dateDisplay, description, imageId, altText, medium, aspectRatio (real), colorHue, colorSaturation, colorLightness (real), lqip, feedOrder (nullable int), fetchedAt, pickedAt (nullable datetime: when the daily task picked it).
- collections: id (autoincrement), name (1-40 chars), description, createdAt.
- collection_items: collectionId (FK, cascade delete), artworkId (FK), addedAt; PK (collectionId, artworkId).
Turn on foreign keys in beforeOpen. AppDatabase.defaults() uses driftDatabase(name: 'artpocket', native: DriftNativeOptions(shareAcrossIsolates: true)).
Add an extension on Artwork: imageUrl({width}) for the IIIF URL, artistName (first line of artist), artistOrigin (the other lines), displayRatio (aspectRatio clamped to 0.5..1.8, default 0.8).
Add memoryDatabase() to test/helpers/fakes.dart. Commit.
```

### A3. Repositories and DI
```
Do step A3 only.
- ArtworkRepository(api, db): watchFeed(), fetchFeedPage(page) (offline-first: upsert into drift, page 1 resets feedOrder, skip artworks without image), watchArtwork(id), ensureArtwork(id), search(query) (caches results; when offline falls back to a LIKE search in the database, rethrows if nothing is cached), watchRecentPicks(limit 3) ordered by pickedAt desc, pickDailyArtwork() (random page, sets pickedAt = now), watchByArtist(name) for "More by".
- CollectionRepository(db): watchCollections() with item counts, watchCollection(id), watchEntries(id), watchCollectionIdsFor(artworkId), create, update, delete, addArtwork, removeArtwork.
- SettingsRepository(prefs): themeMode, dailyPickEnabled (default true), wifiOnly, permissionAsked.
- lib/di/providers.dart with Riverpod providers for all of them (sharedPreferencesProvider is overridden in main).
- A user-friendly error message helper in lib/data/errors.dart, so the UI never imports dio.
Unit tests: repository feed + offline search fallback, collections create/rename/delete with counts. Commit.
```
**Checkpoint 1:** A opens a PR `data -> main`, B reviews and merges.

### B1. Theme, fonts, navigation (in parallel with A1-A3)
```
Read CLAUDE.md, design/DESIGN.md and the screenshots in design/screens/. Do step B1 only.
- Register the fonts in assets/fonts/ in pubspec.yaml: "Newsreader" (Regular, Medium 500, Italic), "Newsreader Display" (Regular, Italic), "Schibsted Grotesk" (400, 500, 600).
- lib/ui/theme/: dark and light ColorSchemes with the exact colours from DESIGN.md, ThemeData for both, and a ThemeExtension with our text styles (artist, meta, title italic, titleLarge, display, body). Pill-shaped buttons and chips, rounded image radius 16.
- AppTheme.forArtwork(base, hue, saturation, lightness): a ColorScheme.fromSeed from the artwork colour with a dark (or light) tinted surface.
- lib/di/router.dart: go_router StatefulShellRoute.indexedStack with 4 tabs and the floating pill bottom bar from the design (active tab shows its label, others icons only with Semantics labels). Placeholder screens for now.
- app.dart with MaterialApp.router, theme, darkTheme, themeMode (temporary: ThemeMode.dark).
Commit.
```

### B2. Shared widgets (before A3 is merged, use only stub data)
```
Do step B2 only. In lib/ui/widgets/ build, matching the design:
- ArtworkImage: cached network image with the lqip preview as placeholder and error widget.
- ArtworkCard (masonry item: image in real ratio, radius 16, artist + italic title) and ArtworkRow (64x80 thumbnail, artist, italic title, date).
- State views: skeleton loading (shapes like the design, no spinner), ErrorView with "Try again", EmptyView with an action, OfflinePill.
- A widgets gallery screen under /dev (debug builds only) showing them with hardcoded sample values, so we can check them before the data layer is merged.
Commit.
```

---

## Saturday evening (after Checkpoint 1)

### B3. Discover and Artwork detail
```
Do step B3 only. Using the providers from lib/di/providers.dart:
- DiscoverNotifier (state: items, refreshing, loadingMore, error; a sealed view type Loading/Error/Empty/Data). Pull to refresh, load more near the end.
- DiscoverScreen as in design/screens/discover_*.png: wordmark, carousel of recent picks ("Today", "Yesterday", "2 days ago"), chips that open the Search tab with that query, masonry grid (SliverMasonryGrid). OfflinePill when the refresh failed but items are shown.
- ArtworkScreen as in detail_*.png: full-bleed image, AnimatedTheme with AppTheme.forArtwork, wall label, "Add to collection" button (opens a sheet; wire it in B4), description, "More by" row. The route is /discover/artwork/:id (also under search and collections); pass the Artwork in go_router extra so the first frame has it.
- Tapping the image opens a full-screen viewer (InteractiveViewer, 843px image, close button).
Commit after each screen.
```

### A4. Background task and notifications
```
Do step A4 only.
- lib/background/: WorkManager callbackDispatcher that calls ArtworkRepository.pickDailyArtwork() and shows a notification with a big picture of the artwork (download the 400px image to a temp file for BigPictureStyleInformation; fall back to big text). A DailyPickScheduler interface + Workmanager implementation: ensureScheduled (keep), schedule (replace) with NetworkType.connected or unmetered (Wi-Fi only), cancel, runNow (one-off).
- NotificationService interface + implementation with requestPermission() for Android 13+.
- main.dart: init prefs, notifications, Workmanager; ensureScheduled if enabled; ProviderScope overrides.
- SettingsNotifier in lib/ui/settings/settings_notifier.dart: theme mode, daily pick on/off (schedules/cancels), wifi only (reschedules), runNow, requestPermission, markPermissionAsked.
- Unit tests for SettingsNotifier with a mocktail scheduler. Commit.
```

### B4. Collections, form, Settings
```
Do step B4 only, matching the design PNGs:
- CollectionsScreen (fanned 3-card decks, "New collection" dashed card, empty state), CollectionDetailScreen (masonry, notes, Edit, Delete with a confirm dialog).
- CollectionsController (Notifier) with validateName (non-empty, max 40), save (create or edit, optionally adding an artwork), delete, setMembership.
- "New collection" bottom sheet with Form validation ("Enter a name"), used for create and edit. "Add to collection" sheet with checkboxes + "New collection".
- SettingsScreen wired to SettingsNotifier: segmented System/Light/Dark, switches, Run now, Notifications. Make app.dart use the saved theme mode.
- Notification permission sheet (design: notification_permission.png) shown once on first launch, then the system dialog.
Commit after each screen.
```

### B5. Search
```
Do step B5 only. SearchNotifier with a 400 ms debounce, keeps previous results while loading, ignores stale responses, pause()/resume() for app lifecycle. SearchScreen as in search*.png: field, suggestion chips, thin progress bar, results, "Nothing found" and error states. Accept an initial query from the Discover chips. Commit.
```
**Checkpoint 2 (Saturday night):** both PRs merged, app runs end to end.

---

## Sunday

### A5. Migration, lifecycle, tests
```
Do step A5 only.
- Schema v2: add collection_items.note (nullable). Migration in onUpgrade, and test/unit/migration_test.dart that creates a v1 database with raw SQL, opens it as v2, and checks rows survive and note works. Add "Edit note" to collection detail through CollectionsController.
- AppShell lifecycle: AppLifecycleListener; on resume refresh the feed if older than 5 minutes and re-read recent picks; on pause pause the search debounce.
- Unit tests until we have at least 5 meaningful ones: DiscoverNotifier states, SearchNotifier debounce + keeps results, CollectionsController validation.
Commit.
```

### B6. Animations
```
Do step B6 only. Each animation answers a user action; skip all when MediaQuery.disableAnimations is true. Commit after each.
1. Card -> detail Hero, corner radius animating 16 -> 0 in flightShuttleBuilder.
2. Detail background fades from the base surface to the artwork tint (AnimatedTheme 600 ms) - check it works.
3. Discover grid parallax: images move slightly slower than the scroll.
4. Save: bookmark fills with a scale bounce, and a small thumbnail flies to the Collections tab icon (Overlay + Tween).
5. Collection decks fan out further while pressed.
```

### B7. Widget tests and integration test
```
Do step B7 only. Widget tests (stub notifiers/providers, artworks with no imageId): Discover shows error + working "Try again"; the collection form blocks an empty name; the artwork screen shows title and "Add to collection". Integration test in integration_test/: Discover -> artwork -> new collection -> Collections tab -> collection detail, with FakeArtApi and memoryDatabase(). Commit.
```

### A6. Release build and README
```
Do step A6 only. Release signing from android/key.properties (gitignored; tell me the keytool command to run myself, never generate passwords yourself). App icon: run flutter_launcher_icons with flutter_launcher_icons.yaml. Build flutter build apk --release.
README.md: what the app does, track and why, light + dark screenshots (tell us which to take), setup steps, API used, the requirements table with real file paths, extra credit list, how to run tests.
Then run the requirements-checker agent and fix what it finds. Commit.
```

---

## Monday morning (together, no Claude)
1. `flutter analyze` = 0, `flutter test` passes, release APK installed on the demo phone.
2. Full demo: launch, rotate, open artwork, add to a new collection, search, dark/light switch + restart, Settings > Run now -> notification, airplane mode + restart -> saved artworks and collections.
3. A explains B's screens to B, B explains A's repositories to A.

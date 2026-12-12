import 'package:artpocket/background/daily_pick_scheduler.dart';
import 'package:artpocket/background/notification_service.dart';
import 'package:artpocket/data/api/art_api.dart';
import 'package:artpocket/data/api/dio_factory.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:artpocket/data/repositories/settings_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The dependency graph. Every object is created here and gets what it needs
// through its constructor. Tests replace any provider with an override.

final dioProvider = Provider<Dio>((ref) => createDio());

final artApiProvider = Provider<ArtApi>(
  (ref) => ArtApi(ref.watch(dioProvider)),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
});

/// Loading preferences is asynchronous, so `main` does it before the app
/// starts and overrides this provider with the result.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('Override sharedPreferencesProvider in main'),
);

final artworkRepositoryProvider = Provider<ArtworkRepository>(
  (ref) => ArtworkRepository(
    ref.watch(artApiProvider),
    ref.watch(appDatabaseProvider),
  ),
);

final collectionRepositoryProvider = Provider<CollectionRepository>(
  (ref) => CollectionRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(ref.watch(dioProvider)),
);

final dailyPickSchedulerProvider = Provider<DailyPickScheduler>(
  (ref) => WorkmanagerDailyPickScheduler(),
);

/// Downloads images and keeps them on the disk, so the feed has pictures
/// offline. Tests replace it, so they never go to the network.
final imageCacheManagerProvider = Provider<BaseCacheManager>(
  (ref) => DefaultCacheManager(),
);

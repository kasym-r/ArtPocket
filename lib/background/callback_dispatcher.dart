import 'package:artpocket/background/notification_service.dart';
import 'package:artpocket/data/api/art_api.dart';
import 'package:artpocket/data/api/dio_factory.dart';
import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:workmanager/workmanager.dart';

/// Android starts this function when a task is due, even if the app is closed.
/// `vm:entry-point` stops the compiler from removing it as unused.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) => _runTask());
}

/// The app's providers do not exist here, so the task creates its own objects.
Future<bool> _runTask() async {
  final dio = createDio();
  final db = AppDatabase.defaults();
  try {
    final notifications = LocalNotificationService(dio);
    await notifications.initialize();
    return await runDailyPick(
      ArtworkRepository(ArtApi(dio), db),
      notifications,
    );
  } finally {
    await db.close();
    dio.close();
  }
}

/// Picks the artwork of the day and shows it in a notification.
/// Returns false if it failed: then WorkManager tries again later.
Future<bool> runDailyPick(
  ArtworkRepository artworks,
  NotificationService notifications,
) async {
  try {
    final artwork = await artworks.pickDailyArtwork();
    await notifications.showArtwork(artwork);
    return true;
  } on AppFailure {
    return false;
  }
}

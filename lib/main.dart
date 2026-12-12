import 'package:artpocket/app.dart';
import 'package:artpocket/background/callback_dispatcher.dart';
import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
    ],
  );
  await _startBackgroundWork(container);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ArtPocketApp(),
    ),
  );
}

/// Prepares notifications and WorkManager, and schedules the daily task
/// unless the user switched it off.
Future<void> _startBackgroundWork(ProviderContainer container) async {
  await container.read(notificationServiceProvider).initialize();
  await Workmanager().initialize(callbackDispatcher);
  final settings = container.read(settingsRepositoryProvider).read();
  if (settings.dailyPickEnabled) {
    await container
        .read(dailyPickSchedulerProvider)
        .ensureScheduled(wifiOnly: settings.wifiOnly);
  }
}

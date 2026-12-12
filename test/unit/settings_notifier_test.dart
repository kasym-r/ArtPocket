import 'package:artpocket/background/daily_pick_scheduler.dart';
import 'package:artpocket/background/notification_service.dart';
import 'package:artpocket/data/models/app_settings.dart';
import 'package:artpocket/data/repositories/settings_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/settings/settings_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockScheduler extends Mock implements DailyPickScheduler {}

class _MockNotifications extends Mock implements NotificationService {}

void main() {
  late _MockScheduler scheduler;
  late _MockNotifications notifications;
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    scheduler = _MockScheduler();
    notifications = _MockNotifications();
    when(
      () => scheduler.reschedule(wifiOnly: any(named: 'wifiOnly')),
    ).thenAnswer((_) async {});
    when(scheduler.cancel).thenAnswer((_) async {});
    when(scheduler.runNow).thenAnswer((_) async {});
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dailyPickSchedulerProvider.overrideWithValue(scheduler),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);
  });

  SettingsNotifier notifier() => container.read(settingsProvider.notifier);
  AppSettings settings() => container.read(settingsProvider);
  AppSettings saved() => SettingsRepository(prefs).read();

  test('changes and saves the theme', () async {
    await notifier().setThemeMode(ThemeMode.dark);

    expect(settings().themeMode, ThemeMode.dark);
    expect(saved().themeMode, ThemeMode.dark);
    verifyZeroInteractions(scheduler);
  });

  test('switching the daily artwork off cancels the task', () async {
    await notifier().setDailyPickEnabled(false);

    expect(saved().dailyPickEnabled, isFalse);
    verify(scheduler.cancel).called(1);
    verifyNoMoreInteractions(scheduler);
  });

  test('switching it on schedules the task with the Wi-Fi setting', () async {
    await notifier().setDailyPickEnabled(false);
    await notifier().setWifiOnly(true);
    verifyNever(() => scheduler.reschedule(wifiOnly: any(named: 'wifiOnly')));

    await notifier().setDailyPickEnabled(true);

    verify(() => scheduler.reschedule(wifiOnly: true)).called(1);
  });

  test('the Wi-Fi setting changes a running task', () async {
    await notifier().setWifiOnly(true);

    expect(saved().wifiOnly, isTrue);
    verify(() => scheduler.reschedule(wifiOnly: true)).called(1);
  });

  test('runNow starts the task', () async {
    await notifier().runNow();

    verify(scheduler.runNow).called(1);
  });

  test('asks for the permission and remembers that it asked', () async {
    when(notifications.requestPermission).thenAnswer((_) async => false);

    final allowed = await notifier().requestNotificationPermission();

    expect(allowed, isFalse);
    expect(saved().permissionAsked, isTrue);
  });
}

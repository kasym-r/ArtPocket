import 'package:artpocket/background/daily_pick_scheduler.dart';
import 'package:artpocket/data/models/app_settings.dart';
import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// The settings. Every change is shown at once and saved.
class SettingsNotifier extends Notifier<AppSettings> {
  DailyPickScheduler get _scheduler => ref.read(dailyPickSchedulerProvider);

  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).read();

  Future<void> setThemeMode(ThemeMode themeMode) =>
      _save(state.copyWith(themeMode: themeMode));

  /// Switches the daily task on or cancels it.
  Future<void> setDailyPickEnabled(bool enabled) async {
    await _save(state.copyWith(dailyPickEnabled: enabled));
    if (enabled) {
      await _scheduler.reschedule(wifiOnly: state.wifiOnly);
    } else {
      await _scheduler.cancel();
    }
  }

  /// Changes the network condition of the daily task, if it is on.
  Future<void> setWifiOnly(bool wifiOnly) async {
    await _save(state.copyWith(wifiOnly: wifiOnly));
    if (state.dailyPickEnabled) {
      await _scheduler.reschedule(wifiOnly: wifiOnly);
    }
  }

  /// Picks a new artwork of the day now.
  Future<void> runNow() => _scheduler.runNow();

  /// Our own permission sheet is offered only once, on the first launch.
  bool get shouldOfferPermission => !state.permissionAsked;

  /// Shows the Android dialog. Returns true if the user allowed it.
  Future<bool> requestNotificationPermission() async {
    await markPermissionAsked();
    return ref.read(notificationServiceProvider).requestPermission();
  }

  /// Remembers that we asked, so our own sheet appears only once.
  Future<void> markPermissionAsked() =>
      _save(state.copyWith(permissionAsked: true));

  Future<void> _save(AppSettings settings) {
    state = settings;
    return ref.read(settingsRepositoryProvider).save(settings);
  }
}

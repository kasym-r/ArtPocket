import 'package:artpocket/data/models/app_settings.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'theme_mode';
const _dailyPickKey = 'daily_pick_enabled';
const _wifiOnlyKey = 'wifi_only';
const _permissionAskedKey = 'permission_asked';

/// Keeps the settings in shared_preferences, so they survive a restart.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  /// The saved settings, or the default value where nothing is saved.
  AppSettings read() {
    const defaults = AppSettings();
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ??
          defaults.themeMode,
      dailyPickEnabled:
          _prefs.getBool(_dailyPickKey) ?? defaults.dailyPickEnabled,
      wifiOnly: _prefs.getBool(_wifiOnlyKey) ?? defaults.wifiOnly,
      permissionAsked:
          _prefs.getBool(_permissionAskedKey) ?? defaults.permissionAsked,
    );
  }

  /// Saves all settings.
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_themeModeKey, settings.themeMode.name);
    await _prefs.setBool(_dailyPickKey, settings.dailyPickEnabled);
    await _prefs.setBool(_wifiOnlyKey, settings.wifiOnly);
    await _prefs.setBool(_permissionAskedKey, settings.permissionAsked);
  }
}

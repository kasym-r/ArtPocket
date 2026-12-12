import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The user's settings. Immutable: [copyWith] returns a changed copy.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyPickEnabled = true,
    this.wifiOnly = false,
    this.permissionAsked = false,
  });

  final ThemeMode themeMode;

  /// Whether the background task picks an artwork every day.
  final bool dailyPickEnabled;

  /// Whether the background task waits for Wi-Fi.
  final bool wifiOnly;

  /// Whether we already asked for the notification permission.
  final bool permissionAsked;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? dailyPickEnabled,
    bool? wifiOnly,
    bool? permissionAsked,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyPickEnabled: dailyPickEnabled ?? this.dailyPickEnabled,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      permissionAsked: permissionAsked ?? this.permissionAsked,
    );
  }
}

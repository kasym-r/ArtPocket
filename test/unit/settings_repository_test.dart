import 'package:artpocket/data/models/app_settings.dart';
import 'package:artpocket/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SettingsRepository> openRepository() async =>
      SettingsRepository(await SharedPreferences.getInstance());

  test('starts with the default settings', () async {
    SharedPreferences.setMockInitialValues({});

    final settings = (await openRepository()).read();

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.dailyPickEnabled, isTrue);
    expect(settings.wifiOnly, isFalse);
    expect(settings.permissionAsked, isFalse);
  });

  test('a new repository reads the saved settings', () async {
    SharedPreferences.setMockInitialValues({});
    await (await openRepository()).save(
      const AppSettings(
        themeMode: ThemeMode.dark,
        dailyPickEnabled: false,
        wifiOnly: true,
        permissionAsked: true,
      ),
    );

    final settings = (await openRepository()).read();

    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.dailyPickEnabled, isFalse);
    expect(settings.wifiOnly, isTrue);
    expect(settings.permissionAsked, isTrue);
  });

  test('an unknown theme falls back to system', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'sepia'});

    expect((await openRepository()).read().themeMode, ThemeMode.system);
  });
}

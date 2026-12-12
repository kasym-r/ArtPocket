import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/settings/settings_notifier.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: themes, the saved theme mode and the router.
class ArtPocketApp extends ConsumerWidget {
  const ArtPocketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuilds only when the theme mode changes, not on other settings.
    final themeMode = ref.watch(
      settingsProvider.select((settings) => settings.themeMode),
    );
    return MaterialApp.router(
      title: 'ArtPocket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

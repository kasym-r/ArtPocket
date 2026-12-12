import 'package:artpocket/ui/settings/settings_notifier.dart';
import 'package:artpocket/ui/settings/widgets/settings_group.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Theme and the artwork of the day. Every change is saved at once by
/// [SettingsNotifier]; this screen only shows the values and passes taps on.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _runNow(BuildContext context, WidgetRef ref) async {
    await ref.read(settingsProvider.notifier).runNow();
    if (context.mounted) {
      _showMessage(context, 'Picking a new artwork of the day.');
    }
  }

  Future<void> _askNotifications(BuildContext context, WidgetRef ref) async {
    final allowed = await ref
        .read(settingsProvider.notifier)
        .requestNotificationPermission();
    if (!context.mounted) return;
    _showMessage(
      context,
      allowed
          ? 'Notifications are on.'
          : 'Notifications are off. You can turn them on in Android settings.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.lg,
            AppSpacing.pageMargin,
            AppSizes.scrollBottomPadding,
          ),
          children: [
            Semantics(
              header: true,
              child: Text('Settings', style: theme.textTheme.headlineLarge),
            ),
            const SettingsSectionLabel('Appearance'),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  notifier.setThemeMode(selection.first),
            ),
            const SettingsSectionLabel('Artwork of the day'),
            SettingsGroup(
              children: [
                SwitchListTile(
                  title: const Text('Daily artwork'),
                  subtitle: const Text('A new artwork every morning'),
                  value: settings.dailyPickEnabled,
                  onChanged: notifier.setDailyPickEnabled,
                ),
                SwitchListTile(
                  title: const Text('Only on Wi-Fi'),
                  value: settings.wifiOnly,
                  // Means nothing while the daily artwork is off.
                  onChanged: settings.dailyPickEnabled
                      ? notifier.setWifiOnly
                      : null,
                ),
                ListTile(
                  title: const Text('Run now'),
                  trailing: const Icon(Icons.refresh),
                  onTap: () => _runNow(context, ref),
                ),
                ListTile(
                  title: const Text('Notifications'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _askNotifications(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            Text(
              'Data: Art Institute of Chicago',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A short message above the floating tab bar.
void _showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        0,
        AppSpacing.pageMargin,
        AppSizes.scrollBottomPadding,
      ),
    ),
  );
}

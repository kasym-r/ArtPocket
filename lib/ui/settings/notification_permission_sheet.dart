import 'package:artpocket/ui/settings/settings_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/sheet_frame.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows our own sheet once, before the Android dialog. Whatever the user
/// chooses, the app keeps working: without the permission the artwork of
/// the day still appears in Discover, only the notification is missing.
Future<void> offerNotificationPermissionOnce(
  BuildContext context,
  WidgetRef ref,
) async {
  final settings = ref.read(settingsProvider.notifier);
  if (!settings.shouldOfferPermission) return;
  await showAppSheet<void>(context, const NotificationPermissionSheet());
  // Swiped away without a choice: that counts as "Not now".
  if (settings.shouldOfferPermission) await settings.markPermissionAsked();
}

/// "One artwork every morning", with a preview of the notification.
class NotificationPermissionSheet extends ConsumerWidget {
  const NotificationPermissionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.read(settingsProvider.notifier);
    return SafeArea(
      // Scrolls when the screen is low, e.g. in landscape.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          0,
          AppSpacing.pageMargin,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            const _NotificationPreview(),
            Semantics(
              header: true,
              child: Text(
                'One artwork every morning',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              'A quiet daily pick from the Art Institute of Chicago.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            FilledButton(
              onPressed: () async {
                // Opens the Android dialog (Android 13 and newer).
                await settings.requestNotificationPermission();
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Allow notifications'),
            ),
            TextButton(
              onPressed: () async {
                await settings.markPermissionAsked();
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small picture of the notification the user will get. Decorative.
class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondary = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          border: Border.all(color: colors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                Icon(
                  Icons.photo_outlined,
                  size: AppSizes.pillIcon,
                  color: colors.onSurfaceVariant,
                ),
                Text('ArtPocket', style: secondary),
              ],
            ),
            Text('Artwork of the day', style: theme.textTheme.titleMedium),
            Text('Water Lilies by Claude Monet', style: secondary),
          ],
        ),
      ),
    );
  }
}

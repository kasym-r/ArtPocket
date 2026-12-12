import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:material_ui/material_ui.dart';

/// A full-screen error with a friendly message and a "Try again" button.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.failure, required this.onRetry, super.key});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _MessageView(
      icon: failure is OfflineFailure
          ? Icons.cloud_off_outlined
          : Icons.error_outline,
      message: failureMessage(failure),
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}

/// A full-screen message for a list without items.
class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.message,
    this.icon = Icons.collections_outlined,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final IconData icon;

  /// Optional button, e.g. "Refresh" or "New collection".
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _MessageView(
      icon: icon,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Icon badge, serif message and an optional button, centred.
class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = actionLabel;
    final action = onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.messageMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.lg,
            children: [
              Container(
                width: AppSizes.stateBadge,
                height: AppSizes.stateBadge,
                decoration: ShapeDecoration(
                  color: colors.surfaceContainer,
                  shape: CircleBorder(side: BorderSide(color: colors.outline)),
                ),
                child: Icon(
                  icon,
                  size: AppSizes.stateIcon,
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                message,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (label != null && action != null)
                FilledButton(onPressed: action, child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}

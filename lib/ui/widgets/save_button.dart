import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:artpocket/ui/widgets/glass_button.dart';
import 'package:material_ui/material_ui.dart';

/// A glass pill with a bookmark. The bookmark is filled when the artwork is
/// in at least one collection. It only draws; the caller decides what a tap
/// does.
class SaveButton extends StatelessWidget {
  const SaveButton({
    required this.saved,
    required this.onPressed,
    this.showLabel = false,
    super.key,
  });

  final bool saved;
  final VoidCallback onPressed;

  /// Shows "Save" or "Saved" next to the icon.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = saved ? 'Saved' : 'Save';
    return Semantics(
      button: true,
      selected: saved,
      label: label,
      excludeSemantics: true,
      child: GlassSurface(
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTapTarget,
              minHeight: AppSizes.minTapTarget,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: showLabel ? AppSpacing.md : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  // The new icon fades in when the state changes.
                  AnimatedSwitcher(
                    duration: AppMotion.stateChange,
                    child: Icon(
                      saved ? Icons.bookmark : Icons.bookmark_border,
                      key: ValueKey(saved),
                      size: AppSizes.navIcon,
                      color: colors.onSurface,
                    ),
                  ),
                  if (showLabel)
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:artpocket/ui/widgets/glass_button.dart';
import 'package:material_ui/material_ui.dart';

/// The empty bookmark starts a little smaller and grows into the full one.
const _startScale = 0.8;

/// A glass pill with a bookmark. The bookmark is filled when the artwork is
/// in at least one collection. It only draws; the caller decides what a tap
/// does.
class SaveButton extends StatefulWidget {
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
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton>
    with SingleTickerProviderStateMixin {
  /// 0: not saved, 1: saved. We run it ourselves when [SaveButton.saved]
  /// changes; it plays once and never loops.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.stateChange,
    value: widget.saved ? 1 : 0,
  );

  /// Eases out, without overshoot: no bounce, as the design asks.
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.stateChangeCurve,
  );

  @override
  void didUpdateWidget(SaveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.saved == widget.saved) return;
    final target = widget.saved ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Animations are off in Android: jump straight to the end.
      _controller.value = target;
    } else {
      _controller.animateTo(target);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = widget.saved ? 'Saved' : 'Save';
    return Semantics(
      button: true,
      selected: widget.saved,
      label: label,
      excludeSemantics: true,
      child: GlassSurface(
        child: InkWell(
          onTap: widget.onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTapTarget,
              minHeight: AppSizes.minTapTarget,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.showLabel ? AppSpacing.md : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  _BookmarkIcon(progress: _progress, color: colors.onSurface),
                  if (widget.showLabel)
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

/// The empty bookmark fades out while the filled one fades in and grows.
class _BookmarkIcon extends StatelessWidget {
  const _BookmarkIcon({required this.progress, required this.color});

  final Animation<double> progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FadeTransition(
          opacity: ReverseAnimation(progress),
          child: Icon(
            Icons.bookmark_border,
            size: AppSizes.navIcon,
            color: color,
          ),
        ),
        FadeTransition(
          opacity: progress,
          child: ScaleTransition(
            scale: Tween(begin: _startScale, end: 1.0).animate(progress),
            child: Icon(Icons.bookmark, size: AppSizes.navIcon, color: color),
          ),
        ),
      ],
    );
  }
}

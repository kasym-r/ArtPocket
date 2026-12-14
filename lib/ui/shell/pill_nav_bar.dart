import 'dart:ui' show ImageFilter;

import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// One tab of the bar.
class NavDestination {
  const NavDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The four tabs, in the order of the router branches.
const navDestinations = [
  NavDestination('Discover', Icons.explore_outlined, Icons.explore),
  NavDestination('Search', Icons.search, Icons.search),
  NavDestination('Collections', Icons.bookmarks_outlined, Icons.bookmarks),
  NavDestination('Settings', Icons.tune, Icons.tune),
];

/// The floating glass pill from design/reference/discover.html. The selected
/// tab shows its icon and label, the others only an icon. A vertical bar, for
/// the side of a wide screen, has only icons.
class PillNavBar extends StatelessWidget {
  const PillNavBar({
    required this.selectedIndex,
    required this.onSelected,
    this.direction = Axis.horizontal,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppGlass.blurSigma,
          sigmaY: AppGlass.blurSigma,
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surface.withValues(alpha: AppGlass.opacity),
            shape: StadiumBorder(
              side: BorderSide(
                color: colors.outline,
                width: AppGlass.borderWidth,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Flex(
              direction: direction,
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                for (var index = 0; index < navDestinations.length; index++)
                  // Only the selected tab has a label that can get shorter.
                  Flexible(
                    flex: index == selectedIndex ? 1 : 0,
                    child: _NavItem(
                      destination: navDestinations[index],
                      selected: index == selectedIndex,
                      showsLabel:
                          index == selectedIndex &&
                          direction == Axis.horizontal,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.showsLabel,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final bool showsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurfaceVariant;
    final item = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTapTarget,
            minHeight: AppSizes.minTapTarget,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: showsLabel ? AppSpacing.lg : 0,
          ),
          decoration: ShapeDecoration(
            // Fades the pill in and out instead of switching it.
            color: colors.primary.withValues(alpha: selected ? 1 : 0),
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: AppSizes.navIcon,
                color: foreground,
              ),
              // On a narrow phone with large text the label ends in "…"
              // instead of pushing the bar off the screen.
              if (showsLabel)
                Flexible(
                  child: Text(
                    destination.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: showsLabel
          ? item
          : Tooltip(
              message: destination.label,
              excludeFromSemantics: true,
              child: item,
            ),
    );
  }
}

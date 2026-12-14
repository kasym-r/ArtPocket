import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/widgets/carousel_layout.dart';
import 'package:artpocket/ui/discover/widgets/daily_pick_card.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Page dots: the current one is a short bar.
const _dotSize = 6.0;
const _activeDotWidth = 16.0;

/// The latest artworks of the day, swiped one by one. Hidden until the
/// background task has picked at least one.
class DailyCarousel extends ConsumerWidget {
  const DailyCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(recentPicksProvider)) {
      AsyncData(:final value) when value.isNotEmpty => LayoutBuilder(
        builder: (context, constraints) {
          final layout = CarouselLayout.of(context, constraints.maxWidth);
          return _Carousel(
            // A PageController cannot change its fraction, so after a
            // rotation the new key creates a new state and controller.
            key: ValueKey(layout.cardFraction),
            picks: value,
            layout: layout,
          );
        },
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Carousel extends StatefulWidget {
  const _Carousel({required this.picks, required this.layout, super.key});

  final List<Artwork> picks;
  final CarouselLayout layout;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  late final _controller = PageController(
    viewportFraction: widget.layout.cardFraction,
  );

  /// Only for the dots; it is lost on purpose when the screen is rebuilt.
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Semantics(
      label: 'Artworks of the day',
      container: true,
      child: Column(
        spacing: AppSpacing.md,
        children: [
          SizedBox(
            height: widget.layout.cardSize.height,
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              itemCount: widget.picks.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.pageMargin,
                ),
                child: DailyPickCard(artwork: widget.picks[index], now: now),
              ),
            ),
          ),
          // Wide screens show several cards at once, so dots mean nothing.
          if (widget.picks.length > 1 && !AppLayout.isWide(context))
            _PageDots(count: widget.picks.length, current: _page),
        ],
      ),
    );
  }
}

/// Decorative: a screen reader already hears each card.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          for (var index = 0; index < count; index++)
            AnimatedContainer(
              duration: AppMotion.stateChange,
              curve: AppMotion.stateChangeCurve,
              width: index == current ? _activeDotWidth : _dotSize,
              height: _dotSize,
              decoration: ShapeDecoration(
                color: index == current ? colors.primary : colors.outline,
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
    );
  }
}

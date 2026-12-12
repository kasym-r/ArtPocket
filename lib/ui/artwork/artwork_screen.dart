import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/artwork/artwork_notifier.dart';
import 'package:artpocket/ui/artwork/widgets/artwork_details.dart';
import 'package:artpocket/ui/artwork/widgets/artwork_skeleton.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One artwork, opened by the route `/artwork/:id`. The page is tinted with
/// the artwork's own colour once it has loaded.
class ArtworkScreen extends ConsumerWidget {
  const ArtworkScreen({required this.artworkId, this.link, super.key});

  final int artworkId;

  /// The artwork the tapped list already had. While the database is read,
  /// the page shows it, so the Hero image has somewhere to land.
  final ArtworkLink? link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artwork = ref.watch(artworkProvider(artworkId));
    // A local copy, so Dart knows it stays non-null after the check.
    final preview = link;
    final brightness = Theme.of(context).brightness;
    return AnimatedTheme(
      // Fades from the normal theme to the artwork's colours. Both sides are
      // built by AppTheme, so the animation can blend them.
      data: switch (artwork) {
        AsyncData(:final value) => AppTheme.forArtwork(value, brightness),
        _ => AppTheme.forBrightness(brightness),
      },
      // With animations off in Android, the colour changes at once.
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.surfaceEnter,
      curve: AppMotion.surfaceEnterCurve,
      child: switch (artwork) {
        AsyncData(:final value) => Scaffold(
          body: ArtworkDetails(artwork: value, heroTag: link?.heroTag),
        ),
        AsyncError(:final error) => Scaffold(
          appBar: AppBar(),
          body: _ArtworkFailure(
            failure: toFailure(error),
            onRetry: ref.read(artworkProvider(artworkId).notifier).retry,
          ),
        ),
        _ when preview != null => Scaffold(
          body: ArtworkDetails(
            artwork: preview.artwork,
            heroTag: preview.heroTag,
          ),
        ),
        _ => Scaffold(appBar: AppBar(), body: const ArtworkSkeleton()),
      },
    );
  }
}

/// A missing artwork cannot be fixed by trying again, so it gets its own
/// message; every other failure offers "Try again".
class _ArtworkFailure extends StatelessWidget {
  const _ArtworkFailure({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (failure) {
      NotFoundFailure() => EmptyView(
        message: failureMessage(failure),
        icon: Icons.image_not_supported_outlined,
        actionLabel: 'Back to Discover',
        onAction: () => context.go(AppRoutes.discover),
      ),
      _ => ErrorView(failure: failure, onRetry: onRetry),
    };
  }
}

import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/artwork/artwork_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/glass_button.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How far the user can zoom in.
const _maxZoom = 5.0;

/// The image alone, edge to edge, with pinch to zoom. Route
/// `/artwork/:id/view`; it reads the same artwork as the page below it.
class ArtworkViewerScreen extends ConsumerWidget {
  const ArtworkViewerScreen({required this.artworkId, super.key});

  final int artworkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artwork = ref.watch(artworkProvider(artworkId));
    return Scaffold(
      body: switch (artwork) {
        AsyncData(:final value) => _Viewer(artwork: value),
        AsyncError(:final error) => ErrorView(
          failure: toFailure(error),
          onRetry: ref.read(artworkProvider(artworkId).notifier).retry,
        ),
        _ => const Align(
          alignment: Alignment.topCenter,
          child: LinearProgressIndicator(semanticsLabel: 'Loading artwork'),
        ),
      },
    );
  }
}

class _Viewer extends StatelessWidget {
  const _Viewer({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        InteractiveViewer(
          maxScale: _maxZoom,
          child: Center(
            child: ArtworkImage(
              artwork: artwork,
              width: ArtworkImageWidth.zoom,
              fit: BoxFit.contain,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: GlassIconButton(
                    icon: Icons.close,
                    tooltip: 'Close full-screen viewer',
                    onPressed: () => context.pop(),
                  ),
                ),
                const Spacer(),
                Text(
                  artwork.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Pinch to zoom',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

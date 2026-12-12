import 'package:artpocket/ui/widgets/placeholder_view.dart';
import 'package:material_ui/material_ui.dart';

/// One artwork, opened by the route with its id. Built in step B3.
class ArtworkScreen extends StatelessWidget {
  const ArtworkScreen({required this.artworkId, super.key});

  final int artworkId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderView(title: 'Artwork $artworkId');
}

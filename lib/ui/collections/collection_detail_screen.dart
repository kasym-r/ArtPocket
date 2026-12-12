import 'package:artpocket/ui/widgets/placeholder_view.dart';
import 'package:material_ui/material_ui.dart';

/// One collection, opened by the route with its id. Built in step B3.
class CollectionDetailScreen extends StatelessWidget {
  const CollectionDetailScreen({required this.collectionId, super.key});

  final int collectionId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderView(title: 'Collection $collectionId');
}

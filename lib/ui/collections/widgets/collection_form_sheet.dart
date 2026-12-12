import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/ui/collections/collections_controller.dart';
import 'package:artpocket/ui/collections/widgets/sheet_frame.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the form. Without [collection] it creates a new one (with
/// [firstArtwork] in it, if given); with [collection] it edits it.
/// Returns true if something was saved.
Future<bool> showCollectionFormSheet(
  BuildContext context, {
  Collection? collection,
  Artwork? firstArtwork,
}) async {
  final saved = await showAppSheet<bool>(
    context,
    CollectionFormSheet(collection: collection, firstArtwork: firstArtwork),
  );
  return saved ?? false;
}

/// One form for creating and editing a collection. The rules for the name
/// come from [CollectionsController.validateName].
class CollectionFormSheet extends ConsumerStatefulWidget {
  const CollectionFormSheet({this.collection, this.firstArtwork, super.key});

  final Collection? collection;
  final Artwork? firstArtwork;

  @override
  ConsumerState<CollectionFormSheet> createState() =>
      _CollectionFormSheetState();
}

class _CollectionFormSheetState extends ConsumerState<CollectionFormSheet> {
  final _formKey = GlobalKey<FormState>();

  // Created once with the current values, closed in dispose.
  late final TextEditingController _name;
  late final TextEditingController _description;
  bool _saveFailed = false;

  bool get _isEditing => widget.collection != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.collection?.name);
    _description = TextEditingController(text: widget.collection?.description);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await ref
        .read(collectionsControllerProvider.notifier)
        .save(
          name: _name.text,
          description: _description.text,
          id: widget.collection?.id,
          firstArtworkId: widget.firstArtwork?.id,
        );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _saveFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(collectionsControllerProvider.notifier);
    final saving = ref.watch(collectionsControllerProvider).isLoading;
    final artwork = widget.firstArtwork;
    final colors = Theme.of(context).colorScheme;
    return SheetFrame(
      title: _isEditing ? 'Edit collection' : 'New collection',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            if (artwork != null) _AddingPreview(artwork: artwork),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Evening light',
              ),
              maxLength: maxCollectionNameLength,
              textInputAction: TextInputAction.next,
              validator: controller.validateName,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Notes about this collection',
              ),
              minLines: 2,
              maxLines: 4,
            ),
            if (_saveFailed)
              Text(
                "Couldn't save the collection. Try again.",
                style: TextStyle(color: colors.error),
              ),
            FilledButton(
              onPressed: saving ? null : _submit,
              child: Text(_isEditing ? 'Save changes' : 'Create collection'),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Adding to collection: Water Lilies" with a small thumbnail.
class _AddingPreview extends StatelessWidget {
  const _AddingPreview({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.md,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: ArtworkImage(artwork: artwork),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adding to collection',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                artwork.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

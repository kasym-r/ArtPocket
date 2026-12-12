import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/ui/collections/collections_controller.dart';
import 'package:artpocket/ui/collections/widgets/sheet_frame.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A note is a short personal remark, not an essay.
const _maxNoteLength = 280;

/// Opens the note of one artwork in one collection.
Future<void> showNoteSheet(
  BuildContext context, {
  required int collectionId,
  required CollectionEntry entry,
}) => showAppSheet<void>(
  context,
  NoteSheet(collectionId: collectionId, entry: entry),
);

/// Edits the user's note (saved in the `note` column added in schema
/// version 2) and can remove the artwork from the collection.
class NoteSheet extends ConsumerStatefulWidget {
  const NoteSheet({required this.collectionId, required this.entry, super.key});

  final int collectionId;
  final CollectionEntry entry;

  @override
  ConsumerState<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<NoteSheet> {
  late final TextEditingController _note;

  CollectionsController get _controller =>
      ref.read(collectionsControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: widget.entry.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await _controller.updateNote(
      collectionId: widget.collectionId,
      artworkId: widget.entry.artwork.id,
      note: _note.text,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final removed = await _controller.setMembership(
      collectionId: widget.collectionId,
      artworkId: widget.entry.artwork.id,
      isMember: false,
    );
    if (removed && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(collectionsControllerProvider).isLoading;
    return SheetFrame(
      title: widget.entry.artwork.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Your note',
              hintText: 'e.g. Saw it in Chicago, room 243',
            ),
            maxLength: _maxNoteLength,
            minLines: 2,
            maxLines: 5,
          ),
          FilledButton(
            onPressed: saving ? null : _save,
            child: const Text('Save note'),
          ),
          TextButton(
            onPressed: saving ? null : _remove,
            child: const Text('Remove from collection'),
          ),
        ],
      ),
    );
  }
}

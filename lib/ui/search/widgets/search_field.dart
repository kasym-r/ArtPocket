import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The search field with a clear button. Every change goes straight to the
/// notifier; there is no timer here.
class SearchField extends ConsumerStatefulWidget {
  const SearchField({super.key});

  @override
  ConsumerState<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<SearchField> {
  late final TextEditingController _controller;

  SearchNotifier get _notifier => ref.read(searchProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Starts with the current search, e.g. a topic chosen in Discover.
    _controller = TextEditingController(text: _notifier.query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _notifier.onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    // A chip can start a search without typing: show its word in the field.
    ref.listen(searchProvider, (previous, next) {
      final query = _notifier.query;
      if (_controller.text.trim() != query) _controller.text = query;
    });
    return TextField(
      controller: _controller,
      onChanged: _notifier.onQueryChanged,
      onSubmitted: _notifier.submit,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Artist, title or subject',
        prefixIcon: const Icon(Icons.search),
        // Rebuilt on every key, so the button shows only when there is text.
        suffixIcon: ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, child) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Clear search',
                  onPressed: _clear,
                ),
        ),
        filled: true,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.full)),
        ),
      ),
    );
  }
}

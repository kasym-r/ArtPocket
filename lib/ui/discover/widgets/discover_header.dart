import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/offline_pill.dart';
import 'package:material_ui/material_ui.dart';

/// "ArtPocket" at the top, with a status pill when the shown feed is old.
class DiscoverHeader extends StatelessWidget {
  const DiscoverHeader({this.refreshFailure, super.key});

  /// Not null: the last refresh failed and the feed comes from the database.
  final AppFailure? refreshFailure;

  @override
  Widget build(BuildContext context) {
    final failure = refreshFailure;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Semantics(
            header: true,
            child: Text(
              'ArtPocket',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: failure == null ? null : OfflinePill(failure: failure),
            ),
          ),
        ],
      ),
    );
  }
}

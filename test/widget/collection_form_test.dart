import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/collections/widgets/collection_form_sheet.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  /// A page with one button that opens the form, like the real screens do.
  Future<void> openForm(WidgetTester tester, {Collection? collection}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    showCollectionFormSheet(context, collection: collection),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  /// The names in the database. A one-time query, not a stream: a stream
  /// would keep a fake-time timer waiting after the test.
  Future<List<String>> storedNames(WidgetTester tester) async {
    final rows = await tester.runAsync(() => db.select(db.collections).get());
    return [for (final row in rows!) row.name];
  }

  testWidgets('an empty name shows "Enter a name"', (tester) async {
    await openForm(tester);

    await tester.tap(find.text('Create collection'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(await storedNames(tester), isEmpty);
    await closeTestDatabase(tester, db);
  });

  testWidgets('a valid name creates the collection and closes the form', (
    tester,
  ) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextFormField).first, '  Quiet water ');
    await tester.tap(find.text('Create collection'));
    await tester.pumpAndSettle();

    expect(find.text('New collection'), findsNothing);
    expect(await storedNames(tester), ['Quiet water']);
    await closeTestDatabase(tester, db);
  });

  testWidgets('the same form edits an existing collection', (tester) async {
    final collection = Collection(
      id: 1,
      name: 'Portraits',
      createdAt: DateTime(2026, 12, 13),
    );
    await openForm(tester, collection: collection);

    expect(find.text('Edit collection'), findsOneWidget);
    expect(find.text('Portraits'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });
}

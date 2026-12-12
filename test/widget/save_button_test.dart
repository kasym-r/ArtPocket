import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:artpocket/ui/widgets/save_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// A save button that flips its own state on tap, like the real one does
  /// through the database. Returns the list of presses.
  Future<List<int>> pumpButton(
    WidgetTester tester, {
    bool showLabel = false,
    bool disableAnimations = false,
  }) async {
    final presses = <int>[];
    var saved = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        // Keeps the real screen size, changes only the animation switch.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) => SaveButton(
                saved: saved,
                showLabel: showLabel,
                onPressed: () {
                  presses.add(presses.length);
                  setState(() => saved = !saved);
                },
              ),
            ),
          ),
        ),
      ),
    );
    return presses;
  }

  /// How visible the filled bookmark is: 0 hidden, 1 fully shown.
  double filledOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byIcon(Icons.bookmark),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('a tap calls onPressed and the label says "Saved"', (
    tester,
  ) async {
    final presses = await pumpButton(tester, showLabel: true);
    expect(find.bySemanticsLabel('Save'), findsOneWidget);

    await tester.tap(find.byType(SaveButton));
    await tester.pumpAndSettle();

    expect(presses, hasLength(1));
    expect(find.bySemanticsLabel('Saved'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('the filled bookmark fades in over the state change time', (
    tester,
  ) async {
    await pumpButton(tester);
    expect(filledOpacity(tester), 0);

    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    await tester.pump(AppMotion.stateChange ~/ 2);
    final halfway = filledOpacity(tester);
    expect(halfway, greaterThan(0));
    expect(halfway, lessThan(1));

    await tester.pump(AppMotion.stateChange);
    expect(filledOpacity(tester), 1);
    // Plays once: pumpAndSettle would time out on a looping animation.
    await tester.pumpAndSettle();
    expect(filledOpacity(tester), 1);
  });

  testWidgets('with animations off the bookmark changes at once', (
    tester,
  ) async {
    await pumpButton(tester, disableAnimations: true);

    await tester.tap(find.byType(SaveButton));
    await tester.pump();

    // Already complete in the first frame after the tap.
    expect(filledOpacity(tester), 1);
  });

  testWidgets('the icon-only button is a 48 dp tap target', (tester) async {
    await pumpButton(tester);

    final size = tester.getSize(find.byType(SaveButton));
    expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
    expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_quest/features/record/widgets/cooking_record_widgets.dart';
import 'package:pantry_quest/model/cookingRecord.dart';

void main() {
  final record = CookingRecord(
    id: 'rec-1',
    recipeId: 'recipe-1',
    recipeName: 'Fried Rice',
    cookedAt: DateTime(2026, 12, 24, 18, 30),
  );

  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('CookAgainButton', () {
    testWidgets('renders enabled label and invokes callback once', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(CookAgainButton(onPressed: () => taps++)),
      );

      expect(find.text('Cook Again'), findsOneWidget);

      await tester.tap(find.byType(CookAgainButton));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('busy state shows progress and blocks callbacks', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          CookAgainButton(
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(CookAgainButton), warnIfMissed: false);
      await tester.pump();

      expect(taps, 0);
    });

    testWidgets('unavailable state is disabled and labeled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          CookAgainButton(
            isAvailable: false,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.text('Unavailable'), findsOneWidget);

      await tester.tap(find.byType(CookAgainButton), warnIfMissed: false);
      await tester.pump();

      expect(taps, 0);
    });

    testWidgets('null callback keeps the button disabled', (tester) async {
      await tester.pumpWidget(wrap(const CookAgainButton(onPressed: null)));

      expect(find.text('Cook Again'), findsOneWidget);

      await tester.tap(find.byType(CookAgainButton), warnIfMissed: false);
      await tester.pump();
    });
  });

  group('CookingRecordCard', () {
    testWidgets('renders meal name, date, and image placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(CookingRecordCard(record: record)));

      expect(find.text('Fried Rice'), findsOneWidget);
      expect(find.text('2026-12-24'), findsOneWidget);
      expect(
        find.byKey(const Key('cooking_record_image_placeholder')),
        findsOneWidget,
      );
    });

    testWidgets('supports a custom date formatter', (tester) async {
      await tester.pumpWidget(
        wrap(
          CookingRecordCard(
            record: record,
            dateFormatter: (date) => 'Cooked on ${date.day}/${date.month}',
          ),
        ),
      );

      expect(find.text('Cooked on 24/12'), findsOneWidget);
    });

    testWidgets('invokes Cook Again callback once', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        wrap(
          CookingRecordCard(
            record: record,
            onCookAgain: () => calls++,
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets('unavailable card disables Cook Again and shows status', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        wrap(
          CookingRecordCard(
            record: record,
            isAvailable: false,
            onCookAgain: () => calls++,
          ),
        ),
      );

      expect(find.text('Unavailable'), findsNWidgets(2));

      await tester.tap(
        find.byKey(const Key('cook_again_rec-1')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(calls, 0);
    });

    testWidgets('busy card shows progress and blocks Cook Again', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        wrap(
          CookingRecordCard(
            record: record,
            isCooking: true,
            onCookAgain: () => calls++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('cook_again_rec-1')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(calls, 0);
    });
  });
}
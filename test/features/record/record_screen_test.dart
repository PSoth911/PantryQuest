import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_quest/features/record/screens/record_screen.dart';
import 'package:pantry_quest/features/record/widgets/cooking_record_widgets.dart';
import 'package:pantry_quest/model/cookingRecord.dart';
import 'package:pantry_quest/model/ingredient_category.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';
import 'package:pantry_quest/model/unit.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';

void main() {
  CookingRecord buildRecord({
    required String id,
    required String recipeName,
    required DateTime cookedAt,
    String recipeId = 'recipe-1',
  }) {
    return CookingRecord(
      id: id,
      recipeId: recipeId,
      recipeName: recipeName,
      cookedAt: cookedAt,
    );
  }

  CookingRecordService recordServiceWith(List<CookingRecord> records) {
    final service = CookingRecordService();
    for (final record in records) {
      service.addCookingRecord(record);
    }
    return service;
  }

  Widget wrap(Widget child) => MaterialApp(home: child);

  final friedRice = buildRecord(
    id: 'rec-1',
    recipeName: 'Fried Rice',
    cookedAt: DateTime(2026, 12, 24),
  );

  group('RecordScreen states', () {
    testWidgets('shows loading indicator while loading', (tester) async {
      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            isLoading: true,
          ),
        ),
      );

      expect(find.byKey(const Key('async_loading')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Fried Rice'), findsNothing);
    });

    testWidgets('shows error message and invokes Retry callback', (
      tester,
    ) async {
      var retries = 0;

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            errorMessage: 'Could not load cooking history.',
            onRetry: () => retries++,
          ),
        ),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Could not load cooking history.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(retries, 1);
    });

    testWidgets('refresh button invokes Retry callback', (tester) async {
      var retries = 0;

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            onRetry: () => retries++,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('record_refresh_button')));
      await tester.pump();

      expect(retries, 1);
    });

    testWidgets('shows empty state when there are no records', (tester) async {
      await tester.pumpWidget(
        wrap(RecordScreen(recordService: CookingRecordService())),
      );

      expect(find.text('No cooked meals yet'), findsOneWidget);
      expect(
        find.text('Meals you cook will appear here so you can repeat them.'),
        findsOneWidget,
      );
    });

    testWidgets('renders records newest-first with dates', (tester) async {
      final service = recordServiceWith([
        buildRecord(
          id: 'rec-old',
          recipeName: 'Old Meal',
          cookedAt: DateTime(2026, 12, 20),
        ),
        buildRecord(
          id: 'rec-new',
          recipeName: 'New Meal',
          cookedAt: DateTime(2026, 12, 24),
        ),
      ]);

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: service,
            onCheckAvailability: (_) => true,
          ),
        ),
      );
      await tester.pump();

      final cards = tester
          .widgetList<CookingRecordCard>(find.byType(CookingRecordCard))
          .toList();
      expect(
        cards.map((card) => card.record.recipeName).toList(),
        ['New Meal', 'Old Meal'],
      );
      expect(find.text('2026-12-24'), findsOneWidget);
      expect(find.text('2026-12-20'), findsOneWidget);
    });
  });

  group('RecordScreen Cook Again', () {
    testWidgets('invokes callback once and shows success feedback', (
      tester,
    ) async {
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            onCheckAvailability: (_) => true,
            onCookAgain: (_) async {
              calls++;
            },
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.pump();
      await tester.pump();

      expect(calls, 1);
      expect(find.text('Cooked "Fried Rice" again!'), findsOneWidget);
    });

    testWidgets('prevents double submit while a cook request is pending', (
      tester,
    ) async {
      final completer = Completer<void>();
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            onCheckAvailability: (_) => true,
            onCookAgain: (_) {
              calls++;
              return completer.future;
            },
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.pump();

      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete();
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Cooked "Fried Rice" again!'), findsOneWidget);
    });

    testWidgets('unavailable record disables Cook Again', (tester) async {
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            onCheckAvailability: (_) => false,
            onCookAgain: (_) async {
              calls++;
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Unavailable'), findsNWidgets(2));

      await tester.tap(
        find.byKey(const Key('cook_again_rec-1')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(calls, 0);
    });

    testWidgets('rechecks availability via existing services before cooking', (
      tester,
    ) async {
      final recipeService = RecipeService();
      final pantryService = PantryService();
      final recordService = recordServiceWith([
        buildRecord(
          id: 'rec-1',
          recipeId: 'recipe-1',
          recipeName: 'Pancakes',
          cookedAt: DateTime(2026, 12, 24),
        ),
      ]);

      recipeService.addRecipe(
        Recipe(
          id: 'recipe-1',
          name: 'Pancakes',
          imagePath: 'assets/images/pancakes.png',
          ingredients: [
            RecipeIngredient(
              ingredientName: 'Flour',
              requiredQuantity: 2,
              unit: Unit.can,
            ),
          ],
        ),
      );
      pantryService.addItem(
        PantryItem(
          id: 'item-1',
          name: 'Flour',
          quantity: 1,
          unit: Unit.can,
          expiryDate: null,
          category: IngredientCategory.other,
        ),
      );

      final cookingService = CookingService(
        pantryService: pantryService,
        recipeService: recipeService,
        recordService: recordService,
      );

      Widget buildScreen() => wrap(
        RecordScreen(
          recordService: recordService,
          cookingService: cookingService,
          recipeService: recipeService,
          pantryService: pantryService,
        ),
      );

      await tester.pumpWidget(buildScreen());
      await tester.pump();

      expect(find.text('Unavailable'), findsNWidgets(2));
      await tester.tap(
        find.byKey(const Key('cook_again_rec-1')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(recordService.getAllCookingRecords(), hasLength(1));

      pantryService.addItem(
        PantryItem(
          id: 'item-2',
          name: 'Flour',
          quantity: 2,
          unit: Unit.can,
          expiryDate: null,
          category: IngredientCategory.other,
        ),
      );

      await tester.pumpWidget(buildScreen());
      await tester.pump();

      expect(find.text('Cook Again'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.pump();
      await tester.pump();

      expect(recordService.getAllCookingRecords(), hasLength(2));
      expect(pantryService.getAvailableQuantity('Flour', Unit.can), closeTo(1, 1e-9));
      expect(find.text('Cooked "Pancakes" again!'), findsOneWidget);
    });

    testWidgets('treats a missing recipe as unavailable', (tester) async {
      final recipeService = RecipeService();
      final pantryService = PantryService();

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordServiceWith([friedRice]),
            recipeService: recipeService,
            pantryService: pantryService,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Unavailable'), findsNWidgets(2));
    });

    testWidgets('communicates failure from existing cooking action', (
      tester,
    ) async {
      final recordService = recordServiceWith([friedRice]);
      final cookingService = CookingService(
        pantryService: PantryService(),
        recipeService: RecipeService(),
        recordService: recordService,
      );

      await tester.pumpWidget(
        wrap(
          RecordScreen(
            recordService: recordService,
            cookingService: cookingService,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('cook_again_rec-1')));
      await tester.pump();
      await tester.pump();

      expect(find.text('Recipe not found.'), findsOneWidget);
      expect(recordService.getAllCookingRecords(), hasLength(1));
    });
  });
}
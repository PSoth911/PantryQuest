import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_quest/app/app.dart';

void main() {
  testWidgets('App renders home and navigates to cooking history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('PantryQuest'), findsOneWidget);
    expect(find.text('Good Morning!'), findsOneWidget);

    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();

    expect(find.text('Cooking History'), findsOneWidget);
    expect(find.text('No cooked meals yet'), findsOneWidget);
  });
}
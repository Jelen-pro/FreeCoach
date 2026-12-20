import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/nutrition/domain/food_log.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

Future<void> _openNutrition(WidgetTester tester, FakeFoodLogRepository log) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(testApp(foodLog: log));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(NavigationDestination, 'Nutrition'));
  await tester.pumpAndSettle();
}

void main() {
  test('changing servings rescales the saved nutrition', () {
    final dish = testCatalog().dishes.firstWhere((d) => d.id == 'idli');
    final one = FoodLogEntry.fromDish(dish, MealSlot.breakfast, 1, id: 'a');
    final two = one.withServings(2);
    expect(two.servings, 2);
    expect(two.nutrition.kcal, closeTo(one.nutrition.kcal * 2, 0.001));
    expect(two.nutrition.proteinG, closeTo(one.nutrition.proteinG * 2, 0.001));
  });

  test('database rows round-trip', () {
    final dish = testCatalog().dishes.firstWhere((d) => d.id == 'idli');
    final e = FoodLogEntry.fromDish(dish, MealSlot.dinner, 1.5, id: 'a');
    final back = FoodLogEntry.fromRow({...e.toRow(), 'id': 'a'});
    expect(back.meal, MealSlot.dinner);
    expect(back.servings, 1.5);
    expect(back.dishName, 'Idli');
    expect(back.nutrition.kcal, closeTo(e.nutrition.kcal, 0.1));
  });

  testWidgets('the Nutrition tab shows five meals and an empty day', (tester) async {
    await _openNutrition(tester, FakeFoodLogRepository());
    for (final m in ['Breakfast', 'Mid-morning snack', 'Lunch', 'Evening snack', 'Dinner']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('0 kcal eaten'), findsOneWidget);
  });

  testWidgets('adding a food logs it and updates the totals', (tester) async {
    final log = FakeFoodLogRepository();
    await _openNutrition(tester, log);

    await tester.tap(find.byKey(const Key('add-breakfast')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'idli');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Idli'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add to Breakfast'));
    await tester.pumpAndSettle();

    expect(log.entries, hasLength(1));
    expect(log.entries.single.servings, 1.5);
    expect(find.text('1.5 × 2 idlis'), findsOneWidget);
    expect(find.text('0 kcal eaten'), findsNothing);

    await tester.tap(find.byTooltip('Remove Idli'));
    await tester.pumpAndSettle();
    expect(log.entries, isEmpty);
  });

  testWidgets('the picker hides foods that break the diet', (tester) async {
    await _openNutrition(tester, FakeFoodLogRepository());
    await tester.tap(find.byKey(const Key('add-lunch')));
    await tester.pumpAndSettle();

    // The sample profile is vegetarian and eats no eggs.
    await tester.enterText(find.byKey(const Key('search')), 'chicken');
    await tester.pumpAndSettle();
    expect(find.text('Chicken curry'), findsNothing);
    await tester.enterText(find.byKey(const Key('search')), 'egg');
    await tester.pumpAndSettle();
    expect(find.text('Boiled egg'), findsNothing);
    await tester.enterText(find.byKey(const Key('search')), 'dal');
    await tester.pumpAndSettle();
    expect(find.text('Dal tadka'), findsOneWidget);
  });

  testWidgets('Home shows what has been eaten today', (tester) async {
    final log = FakeFoodLogRepository();
    await tester.pumpWidget(testApp(foodLog: log));
    await tester.pumpAndSettle();
    expect(find.text('0 kcal eaten'), findsOneWidget);
    final dish = testCatalog().dishes.firstWhere((d) => d.id == 'roti');
    await log.add(dish, MealSlot.lunch, 2);
    await tester.pumpAndSettle();
    expect(find.text('204 kcal eaten'), findsOneWidget);
  });
}

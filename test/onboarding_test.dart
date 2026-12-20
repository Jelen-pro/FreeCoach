import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/nutrition/domain/nutrition_calculator.dart';
import 'package:freecoach/features/onboarding/domain/user_profile.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_profile_repository.dart';
import 'test_app.dart';

Future<void> _pick(WidgetTester tester, String key, String option) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Next'));
  await tester.pumpAndSettle();
}

void main() {
  test('profile round-trips through its database row', () {
    final p = sampleProfile();
    final row = p.toRow()
      ..['full_name'] = p.fullName
      ..['allergies'] = p.allergies
      ..['disliked_foods'] = p.dislikedFoods;
    final back = UserProfile.fromRow(row)!;
    expect(back.fullName, p.fullName);
    expect(back.goal, p.goal);
    expect(back.heightCm, p.heightCm);
    expect(back.vegetarian, isTrue);
  });

  test('a row that has not finished onboarding is no profile', () {
    expect(UserProfile.fromRow({'onboarded_at': null}), isNull);
  });

  testWidgets('new users complete onboarding and see their targets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final profiles = FakeProfileRepository();
    await tester.pumpWidget(testApp(profiles: profiles));
    await tester.pumpAndSettle();
    expect(find.text('About you'), findsOneWidget);

    // Empty form stays on the first step.
    await _next(tester);
    expect(find.text('About you'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Ravi Kumar');
    await tester.enterText(find.byKey(const Key('birthYear')), '1994');
    await _pick(tester, 'sex', 'Male');
    await tester.enterText(find.byKey(const Key('height')), '175');
    await tester.enterText(find.byKey(const Key('weight')), '75');
    await tester.enterText(find.byKey(const Key('target')), '70');
    await _next(tester);

    expect(find.text('Your goal'), findsOneWidget);
    await _pick(tester, 'goal', 'Weight loss');
    await _pick(tester, 'activity', 'Moderately active (3–5 days a week)');
    await _next(tester);

    expect(find.text('Your food'), findsOneWidget);
    await _next(tester);

    expect(find.text('Your daily targets'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save and start'));
    await tester.pumpAndSettle();

    expect(profiles.saved, hasLength(1));
    expect(profiles.saved.single.goal, FitnessGoal.weightLoss);
    expect(find.text('Hi, Ravi'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('vegetarians are never asked about meat', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(profiles: FakeProfileRepository()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name')), 'Ravi');
    await tester.enterText(find.byKey(const Key('birthYear')), '1994');
    await _pick(tester, 'sex', 'Male');
    await tester.enterText(find.byKey(const Key('height')), '175');
    await tester.enterText(find.byKey(const Key('weight')), '75');
    await tester.enterText(find.byKey(const Key('target')), '70');
    await _next(tester);
    await _pick(tester, 'goal', 'Weight loss');
    await _pick(tester, 'activity', 'Moderately active (3–5 days a week)');
    await _next(tester);

    expect(find.text('Chicken'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vegetarian')));
    await tester.pumpAndSettle();
    expect(find.text('Chicken'), findsNothing);
    expect(find.text('Fish'), findsNothing);
    expect(find.text('Red meat'), findsNothing);
  });

  testWidgets('onboarded users go straight to Home', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.text('Hi, Asha'), findsOneWidget);
  });
}

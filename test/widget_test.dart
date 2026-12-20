import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:freecoach/app/app.dart';

void main() {
  testWidgets('bottom bar opens each of the five sections', (tester) async {
    await tester.pumpWidget(const FreeCoachApp());
    await tester.pumpAndSettle();

    for (final label in [
      'Workout',
      'Nutrition',
      'Progress',
      'Community',
      'Home',
    ]) {
      await tester.tap(find.widgetWithText(NavigationDestination, label));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, label), findsOneWidget);
    }
  });
}

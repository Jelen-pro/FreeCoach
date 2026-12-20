import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/auth/domain/validators.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

Future<FakeAuthRepository> _open(WidgetTester tester, {bool signedIn = false}) async {
  final auth = FakeAuthRepository(signedIn: signedIn);
  await tester.pumpWidget(testApp(auth: auth));
  await tester.pumpAndSettle();
  return auth;
}

void main() {
  test('validators', () {
    expect(validateEmail('a@b.co'), isNull);
    expect(validateEmail('nope'), isNotNull);
    expect(validatePassword('1234567'), isNotNull);
    expect(validatePassword('12345678'), isNull);
    expect(validateCode('123456'), isNull);
    expect(validateCode('12ab56'), isNotNull);
  });

  testWidgets('signed-out users are sent to sign in', (tester) async {
    await _open(tester);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('bad input never reaches the repository', (tester) async {
    final auth = await _open(tester);
    await tester.enterText(find.byKey(const Key('email')), 'bad');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('signing in opens the app, signing out returns', (tester) async {
    final auth = await _open(tester);
    await tester.enterText(find.byKey(const Key('email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['signIn a@b.co']);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('sign up asks for the emailed code, then signs in', (tester) async {
    final auth = await _open(tester);
    await tester.tap(find.text('New here? Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['signUp a@b.co', 'verifySignUp 123456']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}

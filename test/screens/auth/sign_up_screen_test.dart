import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isango_app/core/constants/app_routes.dart';
import 'package:isango_app/core/theme/app_theme.dart';
import 'package:isango_app/screens/auth/sign_up_screen.dart';

Widget _buildHarness({
  SignUpRequest? onCreateAccount,
  Map<String, WidgetBuilder>? extraRoutes,
}) {
  return MaterialApp(
    theme: AppTheme.light(),
    initialRoute: AppRoutes.signUp,
    routes: {
      AppRoutes.signUp: (context) =>
          SignUpScreen(onCreateAccount: onCreateAccount),
      AppRoutes.login: (context) => const Scaffold(
            body: Center(child: Text('LOGIN_STUB')),
          ),
      AppRoutes.verifyEmail: (context) => const Scaffold(
            body: Center(child: Text('VERIFY_EMAIL_STUB')),
          ),
      ...?extraRoutes,
    },
  );
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('signup_submit_button')));
  await tester.tap(find.byKey(const Key('signup_submit_button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows required-field validation when submitted empty',
      (tester) async {
    await tester.pumpWidget(_buildHarness());

    await _tapSubmit(tester);

    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Create a password'), findsOneWidget);
    expect(find.text('Confirm your password'), findsOneWidget);
  });

  testWidgets('shows mismatch error when passwords do not match',
      (tester) async {
    await tester.pumpWidget(_buildHarness());

    await tester.enterText(
      find.byKey(const Key('signup_name_field')),
      'Elie Test',
    );
    await tester.enterText(
      find.byKey(const Key('signup_email_field')),
      'elie@stud.ur.ac.rw',
    );
    await tester.enterText(
      find.byKey(const Key('signup_password_field')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const Key('signup_confirm_field')),
      'secret999',
    );

    await _tapSubmit(tester);

    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('rejects non-university email', (tester) async {
    await tester.pumpWidget(_buildHarness());

    await tester.enterText(
      find.byKey(const Key('signup_name_field')),
      'Elie Test',
    );
    await tester.enterText(
      find.byKey(const Key('signup_email_field')),
      'student@gmail.com',
    );
    await tester.enterText(
      find.byKey(const Key('signup_password_field')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const Key('signup_confirm_field')),
      'secret123',
    );

    await _tapSubmit(tester);

    expect(
      find.text('Please use a valid university email address'),
      findsOneWidget,
    );
  });

  testWidgets('Sign in link navigates to /login', (tester) async {
    await tester.pumpWidget(_buildHarness());

    final link = find.byKey(const Key('signup_signin_link'));
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_STUB'), findsOneWidget);
  });
}

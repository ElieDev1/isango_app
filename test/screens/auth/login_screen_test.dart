import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isango_app/core/constants/app_routes.dart';
import 'package:isango_app/core/theme/app_theme.dart';
import 'package:isango_app/screens/auth/login_screen.dart';

Widget _buildHarness({SignInRequest? onSignIn}) {
  return MaterialApp(
    theme: AppTheme.light(),
    initialRoute: AppRoutes.login,
    routes: {
      AppRoutes.login: (context) => LoginScreen(onSignIn: onSignIn),
      AppRoutes.signUp: (context) => const Scaffold(
            body: Center(child: Text('SIGNUP_STUB')),
          ),
      AppRoutes.home: (context) => const Scaffold(
            body: Center(child: Text('HOME_STUB')),
          ),
    },
  );
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
  await tester.tap(find.byKey(const Key('login_submit_button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows required-field validation when submitted empty',
      (tester) async {
    await tester.pumpWidget(_buildHarness());

    await _tapSubmit(tester);

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('rejects non-university email', (tester) async {
    await tester.pumpWidget(_buildHarness());

    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'student@gmail.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'secret123',
    );

    await _tapSubmit(tester);

    expect(
      find.text('Please enter a valid university email address'),
      findsOneWidget,
    );
  });

  testWidgets('Sign Up link navigates to /signup', (tester) async {
    await tester.pumpWidget(_buildHarness());

    final link = find.byKey(const Key('login_signup_link'));
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text('SIGNUP_STUB'), findsOneWidget);
  });

  testWidgets('valid university email + password navigates to /home',
      (tester) async {
    await tester.pumpWidget(_buildHarness());

    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'elie@stud.ur.ac.rw',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'secret123',
    );

    await _tapSubmit(tester);

    expect(find.text('HOME_STUB'), findsOneWidget);
  });
}

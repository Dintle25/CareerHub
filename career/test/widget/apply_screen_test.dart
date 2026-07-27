// NOTE: this project's real ApplyScreen only reads authProvider (for the
// email field's initial value) - it does not watch jobsProvider at all
// (the brief's mention of a "room dropdown" doesn't apply to this app;
// that's leftover boilerplate from a different template). Only
// authProvider needs overriding here.
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/models/auth_state.dart';
import 'package:career/models/user.dart';
import 'package:career/providers/auth_notifier.dart';
import 'package:career/screens/apply_screen.dart';

const _testEmail = 'test@example.com';

// Subclass-override - this test only needs authProvider to resolve to a
// known, fixed user, not to verify any repository interaction.
class _FakeAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async {
    return const Authenticated(
      user: User(id: 'test-id', email: _testEmail, displayName: 'Test User'),
    );
  }
}

Widget _buildSubject() {
  return ProviderScope(
    overrides: [
      authProvider.overrideWith(() => _FakeAuthNotifier()),
    ],
    // The exact jobId value doesn't matter for these tests - ApplyScreen
    // never reads it back out anywhere in the form itself.
    child: const MaterialApp(
      home: ApplyScreen(jobId: 'test-job-id'),
    ),
  );
}

Future<void> _tapSubmit(WidgetTester tester) async {
  final submitButton = find.widgetWithText(FilledButton, 'Submit Application');
  // The form is long enough that the button sits below the fold in the
  // test's default viewport - tapping an off-screen widget silently
  // fails to hit it at all, so this has to scroll it into view first.
  await tester.ensureVisible(submitButton);
  await tester.pumpAndSettle();
  await tester.tap(submitButton);
  await tester.pumpAndSettle();
}

void main() {
  group('ApplyScreen', () {
    testWidgets('email field is pre-populated from the authenticated user',
        (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pumpAndSettle();

      // Confirms ref.read(authProvider) was used as the email field's
      // initialValue during build() - nothing was tapped or typed.
      expect(find.text(_testEmail), findsOneWidget);
    });

    testWidgets('submitting an empty form shows required errors',
        (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pumpAndSettle();

      await _tapSubmit(tester);

      // findsWidgets (plural) - full_name, cover_letter, years_experience,
      // and start_date are all empty at once, so this exact message
      // should appear more than once simultaneously.
      expect(find.text('This field is required.'), findsWidgets);
    });

    testWidgets('cover letter shorter than 50 characters shows a length error',
        (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(FormBuilderTextField, 'Cover letter'),
        'Too short.',
      );

      await _tapSubmit(tester);

      expect(find.text('Must be at least 50 characters.'), findsOneWidget);
    });

    testWidgets('leaving the portfolio URL empty passes validation',
        (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pumpAndSettle();

      // Portfolio URL is left untouched on purpose - this is the whole
      // point of the test.
      await _tapSubmit(tester);

      // Other required errors are expected here (this submit is
      // otherwise empty) - what matters is that the URL-specific message
      // is not among them.
      expect(find.text('Enter a valid URL.'), findsNothing);
    });

    testWidgets('a non-URL string in the portfolio field shows a URL error',
        (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(FormBuilderTextField, 'Portfolio URL (optional)'),
        'not-a-url',
      );

      await _tapSubmit(tester);

      expect(find.text('Enter a valid URL.'), findsOneWidget);
    });
  });
}
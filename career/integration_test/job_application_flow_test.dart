import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'package:career/main.dart' as app;
import 'package:career/widgets/job_card.dart';

// Read via --dart-define, NOT hardcoded in the file itself, per Step
// 7.2 - the default values below are safe placeholders for anyone who
// clones this repo; the real seed credentials are only ever passed at
// run time, on the command line, never committed.
//
//   patrol test --target integration_test/job_application_flow_test.dart \
//     --dart-define=API_BASE_URL=http://10.0.2.2:5247 \
//     --dart-define=TEST_USER_EMAIL=your.seed.email@example.com \
//     --dart-define=TEST_USER_PASSWORD=your-seed-password
const _testEmail = String.fromEnvironment(
  'TEST_USER_EMAIL',
  defaultValue: 'REPLACE_WITH_SEED_EMAIL',
);
const _testPassword = String.fromEnvironment(
  'TEST_USER_PASSWORD',
  defaultValue: 'REPLACE_WITH_SEED_PASSWORD',
);

void main() {
  patrolTest(
    'full job application flow: login, browse, view detail, apply, submit',
    ($) async {
      // Step 1: cold launch. No token in secure storage on a fresh
      // install/emulator, so GoRouter's redirect sends this straight to
      // the login screen - nothing to assert here beyond letting it
      // settle; Step 2 asserting the login fields exist confirms it.
       app.main();
      await $.pumpAndSettle();

      // Step 2: login. Using $(TextField) positionally since these
      // fields have no visible label text to find by (email/password
      // TextFields in LoginScreen).
      await $(TextField).at(0).enterText(_testEmail);
      await $(TextField).at(1).enterText(_testPassword);
      await $('Sign In').tap();
      await $.pumpAndSettle();

      // Step 3: OS permission dialog guard - REQUIRED. Without this, a
      // fresh emulator install that prompts for a permission (network
      // state, notifications, etc.) leaves the test hanging forever,
      // since the Flutter test engine has no visibility into an
      // OS-native dialog sitting in front of the app.
      if (await $.native.isPermissionDialogVisible()) {
        await $.native.grantPermissionWhenInUse();
      }
      await $.pumpAndSettle();

      // Step 4: jobs screen present, at least one job card visible.
      expect($('CareerHub'), findsOneWidget);
      expect($(JobCard), findsWidgets);

      // Step 5: tap the first job card - job detail screen loads.
      await $(JobCard).at(0).tap();
      await $.pumpAndSettle();

      // Step 6: navigate to the apply screen.
      await $('Apply for this job').tap();
      await $.pumpAndSettle();

      // Step 7: apply screen present, email field pre-populated from the
      // authenticated user - this is exactly the behaviour the widget
      // test for ApplyScreen already covers in isolation; here it's
      // being confirmed against the real, compiled app end-to-end.
      expect($(_testEmail), findsOneWidget);

      // Step 8: fill the required fields. Order matches ApplyScreen's
      // FormBuilderTextField declaration order: full_name(0), email(1,
      // already filled), cover_letter(2), years_experience(3). The
      // portfolio URL field (optional) is left blank on purpose - the
      // widget test already covers that it's allowed to be empty.
      await $(FormBuilderTextField).at(0).enterText('Test Applicant');
      await $(FormBuilderTextField).at(2).enterText(
            'This is a sufficiently long cover letter written only for '
            'automated Patrol testing purposes, well past the fifty '
            'character minimum required by validation.',
          );
      await $(FormBuilderTextField).at(3).enterText('3');

      // Earliest start date - a Flutter Material date picker (inputType
      // is InputType.date only, no time component, so there's no second
      // "OK" tap for a time picker the way a full date+time field would
      // need).
      await $('Earliest start date').tap();
      await $.pumpAndSettle();
      await $('OK').tap();
      await $.pumpAndSettle();

      // Terms checkbox.
      await $(FormBuilderCheckbox).tap();
      await $.pumpAndSettle();

      // Step 9: submit.
      await $('Submit Application').tap();
      await $.pumpAndSettle();

      // Step 10: confirmation.
      expect($('Application submitted!'), findsOneWidget);
    },
  );
}
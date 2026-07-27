import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:career/main.dart';
import 'package:career/core/prefs_provider.dart';
import 'package:career/models/auth_state.dart';
import 'package:career/models/job.dart';
import 'package:career/models/user.dart';
import 'package:career/providers/auth_notifier.dart';
import 'package:career/providers/jobs_notifier.dart';
import 'package:career/widgets/jobs_shimmer.dart';

// A fake JobsNotifier that returns canned data instead of calling the
// repository. flutter test blocks all real HTTP calls (Dio would get a
// blanket 400), so the test must never touch the network at all - this
// is the override Question 4 in Part 1 pointed to.
//
// Note: this extends JobsNotifier (the public, hand-written class), not
// the generated _$JobsNotifier directly. _$JobsNotifier is private
// (leading underscore) and only visible inside jobs_notifier.dart's own
// library - a different file, like this test, can't reference it at all.
// JobsNotifier already extends _$JobsNotifier, so extending JobsNotifier
// and overriding build() achieves the same thing from outside that file.
class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async {
    // Same delay as the original hardcoded provider (Assignment 1.3), so
    // the loading-state assertion below is exercised the same way.
    await Future.delayed(const Duration(milliseconds: 1500));

    return [
      Job(
        id: '1',
        title: 'Junior Flutter Developer',
        company: 'Nova Digital',
        location: 'Bloemfontein, Free State',
        salary: 35000.0,
        employmentType: 'Full-time',
        isOpen: true,
        closingDate: DateTime.now().add(const Duration(days: 14)),
        description: 'Build and maintain our Flutter mobile app.',
      ),
      Job(
        id: '2',
        title: 'Backend Intern',
        company: 'Kopano Systems',
        isOpen: true,
      ),
      Job.expired(
        id: '3',
        title: 'Sales Consultant',
        company: 'Retail Plus',
        closingDate: DateTime.now().subtract(const Duration(days: 5)),
        location: 'Johannesburg, Gauteng',
        employmentType: 'Full-time',
      ),
      Job.draft(
        id: '4',
        title: 'Remote Customer Support Agent',
        company: 'CloudDesk',
        location: 'Remote',
        employmentType: 'Part-time',
      ),
    ];
  }
}

// GoRouter now redirects to /login whenever authNotifierProvider resolves
// to Unauthenticated - without this override, this test would land on
// the login screen instead of the jobs screen it's actually testing.
// Same reasoning as _FakeJobsNotifier: extends the public AuthNotifier,
// not the private generated base class, since a different file (this
// test) can't see that private name at all.
class _FakeAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async {
    return const Authenticated(
      user: User(
        id: 'test-user',
        email: 'test@example.com',
        displayName: 'Test User',
      ),
    );
  }
}

void main() {
  testWidgets(
    'App shows a loading spinner, then job cards, filter chips, and the '
    'NavigationBar destinations',
    (WidgetTester tester) async {
      // filterNotifierProvider (used by the filter chips, via
      // job_providers.dart) reads prefsProvider synchronously in its
      // build() - without a real SharedPreferences instance overridden
      // here, prefsProvider's placeholder throws the moment the chip row
      // builds. setMockInitialValues + getInstance() gives the test a
      // real (fake-backed) SharedPreferences instance to override with,
      // the same override pattern main.dart uses for the actual app.
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      // overrideWith swaps jobsProvider's real implementation for
      // the fake one above. Only this provider changes - everything else
      // in the tree (routing, filters, theming) behaves exactly as normal.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            jobsProvider.overrideWith(() => _FakeJobsNotifier()),
            authProvider.overrideWith(() => _FakeAuthNotifier()),
            prefsProvider.overrideWithValue(prefs),
          ],
          child: const CareerHubApp(),
        ),
      );

      // Shimmer skeleton appears immediately: the router has already
      // resolved to /jobs and mounted HomeScreen, but the (fake)
      // notifier's build() is still an uncompleted Future on this first
      // frame. Updated from CircularProgressIndicator to JobsShimmer -
      // the loading UI changed in Assignment 3.1, Part 6.
      expect(find.byType(JobsShimmer), findsOneWidget);

      // Let the fake future resolve and the widget tree settle.
      await tester.pumpAndSettle();

      // Shimmer is gone once the data has loaded.
      expect(find.byType(JobsShimmer), findsNothing);

      // All four jobs render as cards, found by title.
      expect(find.text('Junior Flutter Developer'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
      expect(find.text('Sales Consultant'), findsOneWidget);
      expect(find.text('Remote Customer Support Agent'), findsOneWidget);

      // Status badges: 2 open jobs show "Open", 2 closed/draft jobs show
      // "Closed".
      expect(find.text('Open'), findsNWidgets(2));
      expect(find.text('Closed'), findsNWidgets(2));

      // Filter chips render for each category.
      expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Full-time'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Part-time'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Contract'), findsOneWidget);

      // NavigationBar destinations - checked for a label collision against
      // every assertion above: no existing assertion uses the exact text
      // "Jobs" or "Saved", so no findsNWidgets counts above needed to change.
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
    },
  );
}

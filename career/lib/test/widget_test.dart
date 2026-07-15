import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/main.dart';
import 'package:career/models/job.dart';
import 'package:career/providers/jobs_notifier.dart';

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
  Future<List<JobListing>> build() async {
    // Same delay as the original hardcoded provider (Assignment 1.3), so
    // the loading-state assertion below is exercised the same way.
    await Future.delayed(const Duration(milliseconds: 1500));

    return [
      JobListing(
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
      JobListing(
        id: '2',
        title: 'Backend Intern',
        company: 'Kopano Systems',
        isOpen: true,
      ),
      JobListing.expired(
        id: '3',
        title: 'Sales Consultant',
        company: 'Retail Plus',
        closingDate: DateTime.now().subtract(const Duration(days: 5)),
        location: 'Johannesburg, Gauteng',
        employmentType: 'Full-time',
      ),
      JobListing.draft(
        id: '4',
        title: 'Remote Customer Support Agent',
        company: 'CloudDesk',
        location: 'Remote',
        employmentType: 'Part-time',
      ),
    ];
  }
}

void main() {
  testWidgets(
    'App shows a loading spinner, then job cards, filter chips, and the '
    'NavigationBar destinations',
    (WidgetTester tester) async {
      // overrideWith swaps jobsNotifierProvider's real implementation for
      // the fake one above. Only this provider changes - everything else
      // in the tree (routing, filters, theming) behaves exactly as normal.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            jobsNotifierProvider.overrideWith(() => _FakeJobsNotifier()),
          ],
          child: const CareerHubApp(),
        ),
      );

      // Spinner appears immediately: the router has already resolved to
      // /jobs and mounted HomeScreen, but the (fake) notifier's build() is
      // still an uncompleted Future on this first frame.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Let the fake future resolve and the widget tree settle.
      await tester.pumpAndSettle();

      // Spinner is gone once the data has loaded.
      expect(find.byType(CircularProgressIndicator), findsNothing);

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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/main.dart';

void main() {
  testWidgets(
    'App shows a loading spinner, then job cards, filter chips, and the '
    'NavigationBar destinations',
    (WidgetTester tester) async {
      // Fix 1 (ConsumerWidget / router): still needs a ProviderScope above
      // the app. MaterialApp.router now resolves the initial route through
      // GoRouter before HomeScreen mounts, but for a simple path like
      // '/jobs' with no redirects that resolution happens synchronously
      // within this same pump, so the spinner still appears right away.
      await tester.pumpWidget(
        const ProviderScope(child: CareerHubApp()),
      );

      // Spinner appears immediately: the router has already resolved to
      // /jobs and mounted HomeScreen, but jobsProvider is still loading.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Fix 2 (async loading): let the simulated delay finish.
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
      expect(find.widgetWithText(ChoiceChip, 'Remote'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Full-time'), findsOneWidget);

      // NavigationBar destinations - new text in the tree since the
      // router/shell was added. Checked for a label collision against
      // every assertion above first: no existing assertion uses the exact
      // text "Jobs" or "Saved" (the "Remote" job title and "Remote" chip
      // are both longer/different strings), so no findsNWidgets counts
      // above needed to change.
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
    },
  );
}
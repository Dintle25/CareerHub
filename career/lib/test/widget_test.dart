import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/main.dart';

void main() {
  testWidgets(
    'HomeScreen shows a loading spinner, then all job cards, '
    'status badges, and filter chips',
    (WidgetTester tester) async {
      // Fix 1 (ConsumerWidget): HomeScreen now needs a ProviderScope above
      // it, or Riverpod throws "no ProviderScope found".
      await tester.pumpWidget(
        const ProviderScope(child: CareerHubApp()),
      );

      // Right after the first pump, jobsProvider is still loading.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Fix 2 (async loading): the old test checked for cards immediately.
      // Now we must let the simulated delay finish before asserting on
      // data, or the cards genuinely don't exist yet.
      await tester.pumpAndSettle();

      // Spinner should be gone once the data has loaded.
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
    },
  );
}
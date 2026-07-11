import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/main.dart';

void main() {
  testWidgets(
    'HomeScreen shows a loading spinner, then all job cards, '
    'status badges, and filter chips',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: CareerHubApp()),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);

      expect(find.text('Junior Flutter Developer'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
      expect(find.text('Sales Consultant'), findsOneWidget);
      expect(find.text('Remote Customer Support Agent'), findsOneWidget);

      expect(find.text('Open'), findsNWidgets(2));
      expect(find.text('Closed'), findsNWidgets(2));

      expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Remote'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Full-time'), findsOneWidget);
    },
  );
}

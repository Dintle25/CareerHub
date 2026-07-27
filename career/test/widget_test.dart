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

class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async {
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
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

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

      expect(find.byType(JobsShimmer), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(JobsShimmer), findsNothing);

      expect(find.text('Junior Flutter Developer'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
      expect(find.text('Sales Consultant'), findsOneWidget);
      expect(find.text('Remote Customer Support Agent'), findsOneWidget);

      expect(find.text('Open'), findsNWidgets(2));
      expect(find.text('Closed'), findsNWidgets(2));

      expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Full-time'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Part-time'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Contract'), findsOneWidget);

      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
    },
  );
}

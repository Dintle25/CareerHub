// NOTE: this project's real JobCard renders every line (company,
// location, employment type) as plain icon+text rows (_MetaRow), not as
// Flutter Chip widgets - only the open/closed status uses a separate
// JobStatusBadge widget. Where the brief says "chip or tag text", these
// tests check for the actual rendered text content (via find.text),
// which is what actually matters: is the real data on screen, not
// whether it happens to be wrapped in a literal Chip.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:career/models/job.dart';
import 'package:career/widgets/job_card.dart';

const _fixtureA = Job(
  id: 'job-1',
  title: 'Frontend Developer',
  company: 'Acme Corp',
  location: 'Cape Town',
  salary: 25000,
  employmentType: 'Full-time',
  isOpen: true,
  closingDate: null,
  description: 'Build things.',
);

// Distinct title, company, AND employment type from fixture A, so tests
// can confirm the card reflects real data rather than hardcoded strings.
const _fixtureB = Job(
  id: 'job-2',
  title: 'Backend Developer',
  company: 'Beta Inc',
  location: 'Johannesburg',
  salary: 30000,
  employmentType: 'Contract',
  isOpen: true,
  closingDate: null,
  description: 'Build other things.',
);

// MaterialApp is required for Theme, Directionality, and MediaQuery -
// JobCard reads Theme.of(context) internally. No ProviderScope needed at
// all, since JobCard takes its data as a constructor parameter and reads
// no providers.
Widget _pumpableJobCard(Job job) {
  return MaterialApp(
    home: Scaffold(
      body: JobCard(job: job),
    ),
  );
}

void main() {
  group('JobCard', () {
    testWidgets('shows the job title, company, and employment type',
        (tester) async {
      await tester.pumpWidget(_pumpableJobCard(_fixtureA));

      expect(find.text(_fixtureA.title), findsOneWidget);
      expect(find.text(_fixtureA.company), findsOneWidget);
      expect(find.text(_fixtureA.employmentType!), findsOneWidget);
    });

    testWidgets('renders the actual fixture data, not hardcoded strings',
        (tester) async {
      await tester.pumpWidget(_pumpableJobCard(_fixtureB));

      // Fixture A's title must NOT appear when fixture B is what was
      // pumped - if it did, that would mean the card is showing a
      // hardcoded string instead of the job passed into it.
      expect(find.text(_fixtureA.title), findsNothing);
      expect(find.text(_fixtureB.title), findsOneWidget);
    });

    testWidgets('employment type reflects the fixture, not a static label',
        (tester) async {
      await tester.pumpWidget(_pumpableJobCard(_fixtureB));

      // Fixture B's employment type ('Contract') is different from
      // fixture A's ('Full-time') - finding the right one and not the
      // other confirms this is real data, not a fixed label.
      expect(find.text(_fixtureB.employmentType!), findsOneWidget);
      expect(find.text(_fixtureA.employmentType!), findsNothing);
    });
  });
}
// NOTE ON NAMING: this project's equivalent of "filteredJobsProvider" is
// visibleJobsProvider (it also folds in sort/search, not just the
// filter - but with the default empty search and default sort order,
// neither of those affects which jobs are included, only their order).
// This project's equivalent of "selectedFilterProvider" is filterProvider
// (a @riverpod-generated notifier backed by SharedPreferences, not a
// plain StateProvider<String> - so it's changed via .notifier.select(),
// not by writing directly to .notifier.state).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:career/core/prefs_provider.dart';
import 'package:career/models/job.dart';
import 'package:career/providers/filter_notifier.dart';
import 'package:career/providers/job_providers.dart';
import 'package:career/providers/jobs_notifier.dart';

// Subclass-override, not mocktail - this test only needs jobsProvider to
// return fixed data, not to verify any repository interaction.
class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async => _fixtureJobs;
}

// At least three jobs, at least two distinct employmentType values -
// matches the real filter chip options from Assignment 3.1
// (All / Full-time / Part-time / Contract).
const _fixtureJobs = [
  Job(
    id: 'job-1',
    title: 'Frontend Developer',
    company: 'Acme Corp',
    location: 'Cape Town',
    salary: 25000,
    employmentType: 'Full-time',
    isOpen: true,
    closingDate: null,
    description: 'Build things.',
  ),
  Job(
    id: 'job-2',
    title: 'Backend Developer',
    company: 'Beta Inc',
    location: 'Johannesburg',
    salary: 30000,
    employmentType: 'Full-time',
    isOpen: true,
    closingDate: null,
    description: 'Build other things.',
  ),
  Job(
    id: 'job-3',
    title: 'Freelance Designer',
    company: 'Gamma Studio',
    location: 'Durban',
    salary: 15000,
    employmentType: 'Contract',
    isOpen: true,
    closingDate: null,
    description: 'Design things.',
  ),
  Job(
    id: 'job-4',
    title: 'Support Agent',
    company: 'Delta Support',
    location: 'Remote',
    salary: 12000,
    employmentType: 'Part-time',
    isOpen: true,
    closingDate: null,
    description: 'Help people.',
  ),
];

void main() {
  // Shared helper: builds a container with the fake jobs notifier and a
  // real (mock-backed) SharedPreferences instance, since filterProvider
  // reads prefsProvider synchronously in its own build() - without a
  // real instance overridden here, that placeholder throws the moment
  // anything reads filterProvider.
  Future<ProviderContainer> buildContainer() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        jobsProvider.overrideWith(() => _FakeJobsNotifier()),
        prefsProvider.overrideWithValue(prefs),
      ],
      // See jobs_notifier_test.dart - Riverpod 3.0 retries failing
      // providers automatically by default; disabled here defensively so
      // any accidental failure fails fast instead of retrying for
      // several seconds.
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);
    return container;
  }

  group('visibleJobsProvider (filteredJobsProvider equivalent)', () {
    test('All filter returns the full list', () async {
      final container = await buildContainer();

      await container.read(jobsProvider.future);

      final result = container.read(visibleJobsProvider).value;

      expect(result, isNotNull);
      expect(result!.length, _fixtureJobs.length);
    });

    test('a specific filter returns only the matching subset', () async {
      final container = await buildContainer();

      await container.read(jobsProvider.future);

      container.read(filterProvider.notifier).select('Full-time');
      final result = container.read(visibleJobsProvider).value!;

      expect(result.length, 2);
      expect(result.every((job) => job.employmentType == 'Full-time'), true);
      expect(result.any((job) => job.employmentType == 'Contract'), false);
      expect(result.any((job) => job.employmentType == 'Part-time'), false);
    });

    test('changing the filter updates the result', () async {
      final container = await buildContainer();

      await container.read(jobsProvider.future);

      container.read(filterProvider.notifier).select('Full-time');
      final fullTimeResult = container.read(visibleJobsProvider).value!;

      container.read(filterProvider.notifier).select('Contract');
      final contractResult = container.read(visibleJobsProvider).value!;

      expect(fullTimeResult, isNot(equals(contractResult)));

      expect(fullTimeResult.length, 2);
      expect(
        fullTimeResult.every((job) => job.employmentType == 'Full-time'),
        true,
      );

      expect(contractResult.length, 1);
      expect(
        contractResult.every((job) => job.employmentType == 'Contract'),
        true,
      );
    });
  });
}
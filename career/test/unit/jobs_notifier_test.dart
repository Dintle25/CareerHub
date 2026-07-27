import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:career/data/api_result.dart';
import 'package:career/data/jobs_repository.dart';
import 'package:career/models/job.dart';
import 'package:career/providers/jobs_notifier.dart';

// The complete mock definition - no code generation needed. mocktail
// generates a working fake at runtime from this one line, since
// JobsRepository has no final fields it needs a real constructor for.
class MockJobsRepository extends Mock implements JobsRepository {}

// Top-level const fixtures, not built inside each test - if two tests
// each built their own "similar" Job by hand, they could silently drift
// apart the moment the Job model changes and only one copy gets updated.
const _job1 = Job(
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

const _job2 = Job(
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

const _testJobs = [_job1, _job2];

// Waits for jobsProvider to leave its loading state, reacting directly to
// the actual state change instead of guessing how many event-loop turns
// are enough. Used instead of awaiting jobsProvider.future directly,
// since that proved unreliable to await cleanly in this test environment.
Future<void> _waitUntilSettled(ProviderContainer container) async {
  if (!container.read(jobsProvider).isLoading) return;

  final completer = Completer<void>();
  final subscription = container.listen(jobsProvider, (previous, next) {
    if (!next.isLoading && !completer.isCompleted) {
      completer.complete();
    }
  });

  await completer.future;
  subscription.close();
}

void main() {
  late MockJobsRepository mockRepository;

  setUp(() {
    mockRepository = MockJobsRepository();
    // Every test goes through build()'s cache-then-network path, which
    // reads the cache first regardless of what's actually being tested -
    // stubbed to empty here so it never interferes with the
    // network-driven assertions in each test below.
    when(() => mockRepository.getCachedJobs())
        .thenAnswer((_) async => <Job>[]);
  });

  // Shared helper, used by every test instead of each one duplicating its
  // own container setup - and registers disposal every time, so nothing
  // leaks between tests (see Part 1, Question 2).
  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        jobsRepositoryProvider.overrideWithValue(mockRepository),
      ],
      // Riverpod 3.0 retries a failing provider automatically (up to 10
      // times, with backoff from 200ms to 6.4s) - our mock fails
      // identically every time, so without this, the "loading to error"
      // and "recovers after error" tests would sit through several real
      // retry cycles before ever settling. Disabling retry here is
      // test-only - it doesn't touch the app's real retry behaviour.
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);
    return container;
  }

  group('JobsNotifier', () {
    test(
        'transitions from loading to data when getJobsRepository returns Success',
        () async {
      when(() => mockRepository.getJobs())
          .thenAnswer((_) async => const Success(_testJobs));

      final container = buildContainer();

      expect(container.read(jobsProvider), isA<AsyncLoading>());

      await _waitUntilSettled(container);

      expect(container.read(jobsProvider).value, _testJobs);
      verify(() => mockRepository.getJobs()).called(1);
    });

    test(
        'transitions from loading to error when getJobsRepository returns Failure',
        () async {
      when(() => mockRepository.getJobs())
          .thenAnswer((_) async => const Failure('Something went wrong.'));

      final container = buildContainer();

      expect(container.read(jobsProvider), isA<AsyncLoading>());

      await _waitUntilSettled(container);

      expect(container.read(jobsProvider), isA<AsyncError>());
      verify(() => mockRepository.getJobs()).called(1);
    });

    test('recovers to data after refresh() following an error', () async {
      var callCount = 0;
      when(() => mockRepository.getJobs()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return const Failure('Something went wrong.');
        }
        return const Success(_testJobs);
      });

      final container = buildContainer();

      // Let the first (failing) build settle - already covered as its
      // own behaviour in the test above.
      await _waitUntilSettled(container);
      expect(container.read(jobsProvider), isA<AsyncError>());

      // Listener set up BEFORE calling refresh(), not after - refresh()
      // calls ref.invalidateSelf() which may not flip the state to
      // loading synchronously, so checking "is it loading yet?" right
      // after calling refresh() could race and see the old AsyncError
      // value, wrongly assuming nothing is in flight.
      final completer = Completer<void>();
      final subscription = container.listen(jobsProvider, (previous, next) {
        if (!next.isLoading && !completer.isCompleted) {
          completer.complete();
        }
      });

      container.read(jobsProvider.notifier).refresh();
      await completer.future;
      subscription.close();

      expect(container.read(jobsProvider).value, _testJobs);
      verify(() => mockRepository.getJobs()).called(2);
    });
  });
}
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/api_result.dart';
import '../data/jobs_repository.dart';
import '../models/job.dart';

part 'jobs_notifier.g.dart';

@riverpod
class JobsNotifier extends _$JobsNotifier {
  @override
  Future<List<Job>> build() async {
    final repository = ref.read(jobsRepositoryProvider);

    // Cache first: if there's anything on disk, show it immediately so
    // the UI responds before the network call even starts.
    final cachedJobs = await repository.getCachedJobs();
    if (cachedJobs.isNotEmpty) {
      state = AsyncData(cachedJobs);
    }

    final result = await repository.getJobs();

    // The repository already turned a raw exception into a clean
    // human-readable message (see JobsRepository._messageForDioException).
    // Riverpod's AsyncNotifier only knows how to represent failure as a
    // thrown exception, so Failure's message is re-thrown here - it still
    // ends up as a clean AsyncValue.error for the UI to show, just via
    // the mechanism AsyncNotifier expects.
    return switch (result) {
      Success(:final data) => data,
      // Cache exists and the network failed: show the cached list instead
      // of an error screen - the user must see data, not a failure, when
      // we already have something to show them.
      Failure() when cachedJobs.isNotEmpty => cachedJobs,
      Failure(:final message) => throw Exception(message),
    };
  }

  // Re-fetches the job list and waits for the new data (or new error) to
  // actually be in place before returning - so a caller can await this
  // and know the rebuild has finished, e.g. to stop a pull-to-refresh
  // spinner at the right moment instead of guessing.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
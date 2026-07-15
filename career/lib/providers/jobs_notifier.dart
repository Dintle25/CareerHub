import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/jobs_repository.dart';
import '../models/job.dart';

part 'jobs_notifier.g.dart';

@riverpod
class JobsNotifier extends _$JobsNotifier {
  @override
  Future<List<JobListing>> build() {
    // ref.read, not ref.watch: build() only needs the repository once, to
    // make this one call. It doesn't need to rebuild just because some
    // other provider changes - if the repository itself needs to be
    // rebuilt, that's a decision for whatever depends on THIS provider,
    // not something build() needs to react to on its own.
    return ref.read(jobsRepositoryProvider).getJobs();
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
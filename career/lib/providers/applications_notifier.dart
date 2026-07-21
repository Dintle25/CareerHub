import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/api_result.dart';
import '../data/applications_repository.dart';
import '../models/job_application.dart';

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<JobApplication>> build() async {
    final repository = ref.read(applicationsRepositoryProvider);

    // Cache first: if there's anything on disk, show it immediately so
    // the UI responds before the network call even starts.
    final cached = await repository.getCachedApplications();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repository.fetchAndCacheApplications();

    return switch (result) {
      Success(:final data) => data,
      // Cache exists and the network failed: show the cached list instead
      // of an error screen - the user must see data, not a failure, when
      // we already have something to show them.
      Failure() when cached.isNotEmpty => cached,
      Failure(:final message) => throw Exception(message),
    };
  }

  // Re-fetches (network + re-cache) and waits for the new state to settle,
  // same pattern as JobsNotifier.refresh().
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  // Submits a new application, then refreshes so it shows up in the list
  // immediately - the caller (ApplyDialog) doesn't need to know refresh()
  // even exists, just that calling apply() means "this is now up to date."
  Future<ApiResult<void>> apply({
    required String jobId,
    required String fullName,
    required String email,
    String? phone,
    required int yearsOfExperience,
    required String coverLetter,
    String? linkedInUrl,
    required bool availableImmediately,
    required int noticePeriodWeeks,
  }) async {
    final repository = ref.read(applicationsRepositoryProvider);
    final result = await repository.submitApplication(
      jobId: jobId,
      fullName: fullName,
      email: email,
      phone: phone,
      yearsOfExperience: yearsOfExperience,
      coverLetter: coverLetter,
      linkedInUrl: linkedInUrl,
      availableImmediately: availableImmediately,
      noticePeriodWeeks: noticePeriodWeeks,
    );

    if (result is Success<void>) {
      await refresh();
    }

    return result;
  }
}
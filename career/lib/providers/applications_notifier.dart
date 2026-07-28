import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/api_result.dart';
import '../data/applications_repository.dart';
import '../data/auth_repository.dart';
import '../models/job_application.dart';

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<JobApplication>> build() async {
    // Both read before any await - capturing what's needed right away,
    // per Part 5, rather than reading them mid-flow.
    final repository = ref.read(applicationsRepositoryProvider);
    final authRepository = ref.read(authRepositoryProvider);

    // Cache first: if there's anything on disk, show it immediately so
    // the UI responds before the network call even starts.
    final cached = await repository.getCachedApplications();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repository.fetchAndCacheApplications();

    // Checked before the general Failure case - a 401 means the session
    // itself is gone, not just this one request; showing cached data or
    // a generic error message would be wrong either way, since the real
    // problem is the user needs to log in again.
    if (result case Failure(statusCode: 401)) {
      await authRepository.logout();
      // Throwing here - not just returning cached data - is what puts
      // this provider into AsyncError briefly. That state change is what
      // authStateListenableProvider reacts to, which is what makes
      // GoRouter's redirect fire and send the user to /login before any
      // error widget has a chance to actually render.
      throw Exception('Your session has expired. Please log in again.');
    }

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
    final authRepository = ref.read(authRepositoryProvider);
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

    // Unlike build(), this isn't a case where throwing helps - nothing is
    // watching apply()'s return value the way build()'s AsyncValue state
    // is watched, so there's no "AsyncError briefly" trick to exploit
    // here. Calling logout() is what actually matters: it flips auth
    // state to Unauthenticated on its own, which is what
    // authStateListenableProvider reacts to and what makes the router
    // redirect fire - independent of whatever apply() itself returns.
    if (result case Failure(statusCode: 401)) {
      await authRepository.logout();
      return result;
    }

    if (result is Success<void>) {
      // Not awaited: the caller (the Apply dialog) only needs to know the
      // submission itself succeeded, right now - it shouldn't have to
      // wait for a full list refresh (which also re-fetches every job to
      // rebuild the title/company lookup) just to close and show a
      // success message. The list catches up shortly after, in the
      // background.
      refresh();
    }

    return result;
  }
}
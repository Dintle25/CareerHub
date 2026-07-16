import 'package:career/data/applications_repository.dart';
import 'package:career/models/job_application.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/api_result.dart';

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<JobApplication>> build() async {
    final repository = ref.read(applicationsRepositoryProvider);

    final cached = await repository.getCachedApplications();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repository.fetchAndCacheApplications();

    return switch (result) {
      Success(:final data) => data,
      Failure() when cached.isNotEmpty => cached,
      Failure(:final message) => throw Exception(message),
    };
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
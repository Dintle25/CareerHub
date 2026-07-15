import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/job.dart';
import 'job_dto.dart';

part 'jobs_repository.g.dart';

@riverpod
Dio dio(DioRef ref) {
  final dio = Dio(
    BaseOptions(
      // 10.0.2.2 is the Android emulator's alias for the host machine's
      // localhost. A real device, iOS simulator, or CI runner needs a
      // different address - that's exactly why this is overridable at
      // build/run time instead of hardcoded:
      //   flutter run --dart-define=API_BASE_URL=http://192.168.x.x:5000/api
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000/api',
      ),
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  // Every request and response prints to the terminal - this is how we'll
  // confirm the real JSON shape (and fix job_dto.dart if it's wrong).
  dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

  return dio;
}

@riverpod
JobsRepository jobsRepository(JobsRepositoryRef ref) {
  return JobsRepository(ref.watch(dioProvider));
}

// No Riverpod imports here on purpose. This class only knows about Dio -
// it has no idea a provider is constructing and caching it. That's what
// keeps it swappable and testable without touching Riverpod at all.
class JobsRepository {
  final Dio _dio;

  JobsRepository(this._dio);

  Future<List<JobListing>> getJobs() async {
    final response = await _dio.get('/jobs');

    // The endpoint returns a paginated envelope, not a bare array - see
    // JobsPageDto. Only the `data` list is used for now.
    final page = JobsPageDto.fromJson(response.data as Map<String, dynamic>);

    return page.data.map(JobListing.fromDto).toList();
  }
}
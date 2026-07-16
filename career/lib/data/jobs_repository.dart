import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/job.dart';
import 'api_result.dart';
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

  Future<ApiResult<List<Job>>> getJobs() async {
    try {
      final response = await _dio.get('/jobs');

      // Named record destructuring: _parseJobsPage returns both the
      // parsed jobs and the pagination metadata together, instead of just
      // a bare list - so the call site can use either piece by name,
      // clearly, with no risk of mixing up "which item is which" the way
      // indexing into a plain List or tuple would.
      final (:jobs, :totalCount) =
          _parseJobsPage(response.data as Map<String, dynamic>);

      // Not used for pagination yet, but now available at the call site
      // without re-parsing the response - exactly what the named record
      // was for.
      assert(jobs.length <= totalCount);

      return Success(jobs);
    } on DioException catch (e) {
      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure('Something went wrong while loading jobs.');
    }
  }

  // A human-readable message for each kind of DioException, instead of
  // showing the raw exception (which would be a technical stack trace to
  // a job seeker, not something they can act on).
  String _messageForDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The server took too long to respond. Check your connection and try again.',
      DioExceptionType.connectionError =>
        "Couldn't reach the server. Check your connection and try again.",
      DioExceptionType.badResponse =>
        'The server returned an unexpected response (${e.response?.statusCode}).',
      DioExceptionType.cancel => 'The request was cancelled.',
      _ => 'Something went wrong while loading jobs.',
    };
  }

  // Private helper: the parsing step, pulled out on its own. Returns a
  // named record instead of a bare List so both the parsed jobs and the
  // total count travel together, bound to clear names at the call site.
  ({List<Job> jobs, int totalCount}) _parseJobsPage(
    Map<String, dynamic> json,
  ) {
    // The endpoint returns a paginated envelope, not a bare array - see
    // JobsPageDto.
    final page = JobsPageDto.fromJson(json);
    final jobs = page.data.map(Job.fromDto).toList();
    return (jobs: jobs, totalCount: page.totalCount);
  }
}
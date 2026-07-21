import 'dart:convert';
import 'package:career/models/application_status.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import 'api_result.dart';
import 'job_application_dto.dart';
import 'jobs_repository.dart';
import '../models/job.dart';
import '../models/job_application.dart';

part 'applications_repository.g.dart';

const _cacheKey = 'cached_applications_v2';

@riverpod
ApplicationsRepository applicationsRepository(Ref ref) {
  // Reads dioProvider, sharedPreferencesProvider, and jobsRepositoryProvider
  // from the graph rather than constructing any of them itself.
  return ApplicationsRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
    ref.watch(jobsRepositoryProvider),
  );
}

// No Riverpod imports beyond the provider function above. The class only
// knows about Dio, SharedPreferences, and JobsRepository, all received
// through its constructor.
class ApplicationsRepository {
  final Dio _dio;
  final SharedPreferences _prefs;
  final JobsRepository _jobsRepository;

  ApplicationsRepository(this._dio, this._prefs, this._jobsRepository);

  // Cache-only read - no network call. Stores the already-resolved
  // display fields (id, jobTitle, company, appliedDate, status), not the
  // raw DTO - an offline read has no fresh jobs list to join against, so
  // the join has to happen once, at fetch time, and the *result* gets
  // cached instead.
  Future<List<JobApplication>> getCachedApplications() async {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return [];

    final jsonList = jsonDecode(raw) as List<dynamic>;
    return jsonList.map((item) {
      final map = item as Map<String, dynamic>;
      return JobApplication(
        id: map['id'] as String,
        jobTitle: map['jobTitle'] as String,
        company: map['company'] as String,
        appliedDate: DateTime.parse(map['appliedDate'] as String),
        status: ApplicationStatus.values.byName(map['status'] as String),
      );
    }).toList();
  }

  // Fetches from the API, joins each application against the jobs list to
  // resolve title/company (the applications endpoint only returns a
  // jobId, not the job's details), caches the resolved result, and
  // returns an ApiResult.
  Future<ApiResult<List<JobApplication>>> fetchAndCacheApplications() async {
    try {
      // Confirmed against a real response: versioned route, bare array,
      // not a paginated envelope.
      final response = await _dio.get('/v1/applications');
      final rawList = response.data as List<dynamic>;
      final dtos = rawList
          .map((item) =>
              JobApplicationDto.fromJson(item as Map<String, dynamic>))
          .toList();

      // Reuse the jobs list already being fetched elsewhere in the app,
      // rather than inventing a second way to talk to /jobs.
      final jobsResult = await _jobsRepository.getJobs();
      final jobsById = switch (jobsResult) {
        Success(:final data) => {for (final job in data) job.id: job},
        Failure() => const <String, Job>{},
      };

      final applications = dtos
          .map((dto) => JobApplication.fromDto(
                dto,
                job: jobsById[dto.jobId],
              ))
          .toList();

      final encoded = jsonEncode(applications
          .map((a) => {
                'id': a.id,
                'jobTitle': a.jobTitle,
                'company': a.company,
                'appliedDate': a.appliedDate.toIso8601String(),
                'status': a.status.name,
              })
          .toList());
      await _prefs.setString(_cacheKey, encoded);

      return Success(applications);
    } on DioException catch (e) {
      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure('Something went wrong while loading applications.');
    }
  }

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
      _ => 'Something went wrong while loading applications.',
    };
  }

  // Submits a new application for a job. ASSUMPTION: endpoint path and
  // request body field names not yet confirmed against the real API -
  // check Scalar (POST /api/v1/applications) the same way we checked GET,
  // and adjust the body map below if the real field names differ.
  Future<ApiResult<void>> submitApplication({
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
    try {
      await _dio.post(
        '/v1/applications',
        data: {
          'jobId': jobId,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'yearsOfExperience': yearsOfExperience,
          'coverLetter': coverLetter,
          'linkedInUrl': linkedInUrl,
          'availableImmediately': availableImmediately,
          'noticePeriodWeeks': noticePeriodWeeks,
        },
      );
      return const Success(null);
    } on DioException catch (e) {
      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return const Failure(
          'Something went wrong while submitting your application.');
    }
  }
}
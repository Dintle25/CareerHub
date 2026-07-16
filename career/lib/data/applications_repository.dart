import 'dart:convert';
import 'package:career/models/job_application.dart';
import 'package:career/providers/app_provider.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/api_result.dart';
import '../../../data/jobs_repository.dart' show dioProvider;
import 'job_application_dto.dart';

part 'applications_repository.g.dart';

const _cacheKey = 'cached_applications_v1';

@riverpod
ApplicationsRepository applicationsRepository(ApplicationsRepositoryRef ref) {
  return ApplicationsRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  );
}

class ApplicationsRepository {
  final Dio _dio;
  final SharedPreferences _prefs;

  ApplicationsRepository(this._dio, this._prefs);

  // Cache-only read - no network call.
  Future<List<JobApplication>> getCachedApplications() async {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return [];

    final jsonList = jsonDecode(raw) as List<dynamic>;
    return jsonList
        .map(
            (item) => JobApplicationDto.fromJson(item as Map<String, dynamic>))
        .map(JobApplication.fromDto)
        .toList();
  }

  Future<ApiResult<List<JobApplication>>> fetchAndCacheApplications() async {
    try {
      final response = await _dio.get('/applications');
      final page =
          ApplicationsPageDto.fromJson(response.data as Map<String, dynamic>);
      final applications = page.data.map(JobApplication.fromDto).toList();

      final encoded =
          jsonEncode(page.data.map((dto) => dto.toJson()).toList());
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
}
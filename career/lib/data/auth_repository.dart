import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/auth_state.dart';
import '../models/user.dart';
import 'api_result.dart';

part 'auth_repository.g.dart';

// Used consistently here and in auth_interceptor.dart - one spelling of
// each key, no risk of a typo mismatch between the two files.
const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';

@riverpod
AuthRepository authRepository(Ref ref) {
  // Own plain Dio, no interceptors, never watches dioProvider. Mandatory:
  // using the authenticated Dio here would create the infinite refresh
  // loop described in Question 3 - a failed refresh call would itself
  // trigger another refresh attempt, forever.
  final dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000/api',
      ),
    ),
  );

  return AuthRepository(
    dio: dio,
    storage: const FlutterSecureStorage(),
  );
}

class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  const AuthRepository({
    required Dio dio,
    required FlutterSecureStorage storage,
  })  : _dio = dio,
        _storage = storage;

  Future<String?> readAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  bool isTokenExpired(String token) {
    try {
      final payload = _decodeJwtPayload(token);
      final exp = payload['exp'];
      if (exp == null) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch((exp as int) * 1000);
      return expiry.isBefore(DateTime.now());
    } catch (_) {
      // Anything that goes wrong while decoding is treated as expired -
      // safer to force a re-login than to trust a token we can't read.
      return true;
    }
  }

  User decodeUser(String token) {
    final payload = _decodeJwtPayload(token);
    final email = payload['email'] as String;
    return User(
      id: payload['sub'] as String,
      email: email,
      displayName: (payload['name'] as String?) ?? email,
    );
  }

  Future<ApiResult<User>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final accessToken = response.data['accessToken'] as String;
      final refreshToken = response.data['refreshToken'] as String;

      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);

      return Success(decodeUser(accessToken));
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 400 || statusCode == 401) {
        return const Failure('Incorrect email or password.');
      }
      return Failure(_messageForDioException(e), statusCode: statusCode);
    } catch (_) {
      return const Failure('Something went wrong while logging in.');
    }
  }

  Future<User?> tryRefresh() async {
    final refreshToken = await _storage.read(key: _refreshTokenKey);
    if (refreshToken == null) return null;

    try {
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'] as String;
      await _storage.write(key: _accessTokenKey, value: newAccessToken);

      final newRefreshToken = response.data['refreshToken'] as String?;
      if (newRefreshToken != null) {
        await _storage.write(key: _refreshTokenKey, value: newRefreshToken);
      }

      return decodeUser(newAccessToken);
    } catch (_) {
      // Any failure here means the session can't continue - clear
      // everything rather than leave a half-valid, unusable pair of
      // tokens sitting in storage.
      await _storage.deleteAll();
      return null;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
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
      _ => 'Something went wrong while logging in.',
    };
  }

  // Private static: pure function, no dependency on `this` - just takes a
  // token string and returns the decoded payload map.
  static Map<String, dynamic> _decodeJwtPayload(String token) {
    final segment = token.split('.')[1];

    // Base64URL segments aren't always a multiple of 4 in length, but
    // base64Url.decode requires that - this adds exactly the padding
    // needed, no more.
    final padded = segment.padRight(
      segment.length + (4 - segment.length % 4) % 4,
      '=',
    );

    final decoded = utf8.decode(base64Url.decode(padded));
    return jsonDecode(decoded) as Map<String, dynamic>;
  }
}
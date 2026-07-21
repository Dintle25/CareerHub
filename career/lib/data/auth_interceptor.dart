import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// No Riverpod import here on purpose - this is the data layer. It has no
// idea a provider exists; onUnauthenticated is just a plain callback
// handed to it from outside, which is what keeps this file free of a
// circular import back to the providers layer.

// Must be identical to the constants in auth_repository.dart. If these
// two files' key strings ever diverge, the interceptor reads from a
// different storage slot than the repository writes to.
const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';

const _refreshPath = '/v1/auth/refresh';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage storage;
  final Dio retryDio;
  final void Function() onUnauthenticated;

  bool _isRefreshing = false;
  final List<Completer<String>> _queue = [];

  // NOTE: not `const` - Dart requires every instance field to be `final`
  // for a const constructor, but _isRefreshing and _queue both have to be
  // mutable. This is a regular constructor instead; the first three
  // fields are still required named parameters, as asked.
  AuthInterceptor({
    required this.storage,
    required this.retryDio,
    required this.onUnauthenticated,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.read(key: _accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Case 1: not a 401 at all - nothing to do with tokens here.
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Case 2: the refresh call itself got a 401 - the refresh token is
    // invalid. Trying to refresh again would just loop forever (see Part
    // 1, Question 3), so the session is genuinely over.
    if (err.requestOptions.path.contains(_refreshPath)) {
      _drainQueue(err);
      await storage.deleteAll();
      onUnauthenticated();
      handler.next(err);
      return;
    }

    // Case 3: a refresh is already in progress for a different request -
    // queue this one instead of starting a second concurrent refresh call
    // (see Part 1, Question 3 - concurrent refreshes can look like token
    // reuse to the server).
    if (_isRefreshing) {
      final completer = Completer<String>();
      _queue.add(completer);

      try {
        final newToken = await completer.future;
        final requestOptions = err.requestOptions;
        requestOptions.headers['Authorization'] = 'Bearer $newToken';
        final response = await retryDio.fetch(requestOptions);
        handler.resolve(response);
      } catch (_) {
        handler.next(err);
      }
      return;
    }

    // Case 4: the first 401 to arrive - this one actually performs the
    // refresh. Every other concurrent 401 falls into Case 3 above while
    // this is in progress.
    _isRefreshing = true;
    try {
      final refreshToken = await storage.read(key: _refreshTokenKey);

      if (refreshToken == null) {
        _drainQueue(err);
        await storage.deleteAll();
        onUnauthenticated();
        handler.next(err);
        return;
      }

      final response = await retryDio.post(
        _refreshPath,
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'] as String;
      await storage.write(key: _accessTokenKey, value: newAccessToken);

      final newRefreshToken = response.data['refreshToken'] as String?;
      if (newRefreshToken != null) {
        await storage.write(key: _refreshTokenKey, value: newRefreshToken);
      }

      // Every request that queued up in Case 3 while this refresh was
      // running gets the new token at once.
      for (final completer in _queue) {
        completer.complete(newAccessToken);
      }
      _queue.clear();

      final requestOptions = err.requestOptions;
      requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retriedResponse = await retryDio.fetch(requestOptions);
      handler.resolve(retriedResponse);
    } catch (e) {
      _drainQueue(err);
      await storage.deleteAll();
      onUnauthenticated();
    } finally {
      _isRefreshing = false;
    }
  }

  void _drainQueue(DioException err) {
    for (final completer in _queue) {
      completer.completeError(err);
    }
    _queue.clear();
  }
}
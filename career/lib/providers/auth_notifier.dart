import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/api_result.dart';
import '../data/auth_repository.dart';
import '../models/auth_state.dart';

part 'auth_notifier.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    // ref.read, not ref.watch: build() only needs the repository once, to
    // check the token at cold boot.
    final repository = ref.read(authRepositoryProvider);

    final token = await repository.readAccessToken();
    if (token == null) return const Unauthenticated();

    if (repository.isTokenExpired(token)) {
      final user = await repository.tryRefresh();
      if (user == null) return const Unauthenticated();
      return Authenticated(user: user);
    }

    return Authenticated(user: repository.decodeUser(token));
  }

  Future<void> login(String email, String password) async {
    // Set before any async work starts, so the UI can show a spinner on
    // the login button the instant the user taps it - not after the
    // network call has already begun.
    state = const AsyncData(Authenticating());

    final repository = ref.read(authRepositoryProvider);
    final result = await repository.login(email, password);

    state = switch (result) {
      Success(:final data) => AsyncData(Authenticated(user: data)),
      Failure(:final message) => AsyncData(AuthError(message)),
    };
  }

  // Does NOT import or reference jobs_notifier.dart or any other data
  // notifier - invalidating data providers is the caller's job (the
  // logout button), not this notifier's. Keeping that logic out of here
  // avoids a circular import (see Part 1, Question 4).
  Future<void> logout() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.logout();
    state = const AsyncData(Unauthenticated());
  }
}
// Plain Dart 3 sealed class - no @freezed, no @collection, no part
// directive. The compiler gives exhaustiveness checking on switch
// expressions over this type purely because every subclass below lives in
// this same file - no generated code needed for that guarantee.
import 'user.dart';

sealed class AuthState {
  const AuthState();
}

// Initial state when no token is found in storage at cold boot.
final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

// Emitted only during a login attempt - never during the cold-boot token
// check, which goes straight from nothing-known to Unauthenticated or
// Authenticated once the stored token has been checked.
final class Authenticating extends AuthState {
  const Authenticating();
}

// Emitted when a valid, non-expired token exists, or when login succeeds.
final class Authenticated extends AuthState {
  final User user;

  const Authenticated({required this.user});
}

// Emitted when login fails - bad credentials, or a network error during
// the attempt.
final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
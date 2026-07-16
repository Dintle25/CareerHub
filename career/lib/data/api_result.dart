// Sealed result type for repository calls. No @freezed, no part directive,
// no build_runner needed - see Assignment 2.2 Question 4 for why: `sealed`
// on its own is enough for the compiler to exhaustiveness-check a switch,
// because every subclass has to live in this same file.
sealed class ApiResult<T> {
  const ApiResult();
}

// A successful call, carrying the parsed value.
class Success<T> extends ApiResult<T> {
  final T data;

  const Success(this.data);
}

// A failed call. statusCode is optional because not every failure comes
// from an HTTP response with a status code (e.g. a connection timeout).
class Failure<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});
}
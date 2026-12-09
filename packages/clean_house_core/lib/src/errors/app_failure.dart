/// Shared domain-level failure hierarchy for Clean House applications.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.cause});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message, {super.cause});
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure(super.message, {super.cause});
}

final class ConfigurationFailure extends AppFailure {
  const ConfigurationFailure(super.message, {super.cause});
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure(super.message, {super.cause});
}

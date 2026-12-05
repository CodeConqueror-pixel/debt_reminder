/// Base exception hierarchy for Debt Reminder client layers.
sealed class AppException implements Exception {
  /// Creates an [AppException] with a safe user-facing [message] and optional [cause].
  const AppException(this.message, {this.cause});

  /// Human-readable error message safe for UI or sanitized logs.
  final String message;

  /// Underlying error object, if any.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Exception thrown when client configuration is missing or invalid.
final class ConfigurationException extends AppException {
  /// Creates a [ConfigurationException].
  const ConfigurationException(super.message, {super.cause});
}

/// Exception thrown when input or spreadsheet data fails validation.
final class ValidationException extends AppException {
  /// Creates a [ValidationException].
  const ValidationException(super.message, {super.cause});
}

/// Exception thrown when backend communication fails.
final class NetworkException extends AppException {
  /// Creates a [NetworkException] with an optional HTTP [statusCode].
  const NetworkException(super.message, {this.statusCode, super.cause});

  /// HTTP status code returned by the server, if available.
  final int? statusCode;
}

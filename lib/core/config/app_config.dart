import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Non-secret runtime configuration supplied via `--dart-define`.
///
/// API secrets (WhatsApp access tokens, SMS API keys) MUST NEVER be stored
/// in client configuration.
final class AppConfig {
  /// Creates an immutable [AppConfig].
  const AppConfig({required this.apiBaseUrl, required this.environmentName});

  /// Reads compile-time environment variables with safe development defaults.
  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: ''),
      environmentName: String.fromEnvironment(
        'APP_ENV',
        defaultValue: 'development',
      ),
    );
  }

  /// Base HTTPS URL of the Debt Reminder backend API.
  final String apiBaseUrl;

  /// Current build environment identifier (`development`, `staging`, `production`).
  final String environmentName;

  /// Whether a backend API base URL has been configured.
  bool get hasBackendUrl => apiBaseUrl.trim().isNotEmpty;
}

/// Provides the immutable [AppConfig] to Riverpod consumers.
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/core/config/app_config.dart';
import 'package:debt_reminder/core/errors/app_exception.dart';

void main() {
  group('AppConfig', () {
    test('hasBackendUrl is false when apiBaseUrl is blank', () {
      const config = AppConfig(apiBaseUrl: '   ', environmentName: 'dev');
      expect(config.hasBackendUrl, isFalse);
    });

    test('hasBackendUrl is true when apiBaseUrl is provided', () {
      const config = AppConfig(
        apiBaseUrl: 'https://api.example.com',
        environmentName: 'staging',
      );
      expect(config.hasBackendUrl, isTrue);
    });

    test('appConfigProvider resolves environment defaults cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final config = container.read(appConfigProvider);
      expect(config.environmentName, 'development');
      expect(config.hasBackendUrl, isFalse);
    });
  });

  group('AppException', () {
    test('formats NetworkException cleanly with message', () {
      const error = NetworkException('Request failed', statusCode: 503);
      expect(error.statusCode, 503);
      expect(error.toString(), 'NetworkException: Request failed');
    });
  });
}

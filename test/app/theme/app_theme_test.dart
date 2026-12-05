import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/app/app.dart';
import 'package:debt_reminder/app/theme/app_color_scheme.dart';
import 'package:debt_reminder/app/theme/app_theme.dart';

void main() {
  group('AppTheme & ThemeMode', () {
    test(
      'configures Material 3 light theme with brand and semantic tokens',
      () {
        final theme = AppTheme.light();

        expect(theme.useMaterial3, isTrue);
        expect(theme.colorScheme.brightness, Brightness.light);
        expect(theme.colorScheme.primary, AppColorScheme.primaryNavy);
        expect(theme.colorScheme.secondary, AppColorScheme.secondaryTeal);
        expect(theme.extension<AppSemanticColors>(), AppSemanticColors.light);
      },
    );

    test('configures Material 3 dark theme with dark and semantic tokens', () {
      final theme = AppTheme.dark();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.colorScheme.surface, AppColorScheme.dark.surface);
      expect(theme.extension<AppSemanticColors>(), AppSemanticColors.dark);
    });

    testWidgets(
      'appThemeModeProvider defaults to system and updates MaterialApp',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
        await tester.pumpAndSettle();

        MaterialApp appWidget() =>
            tester.widget<MaterialApp>(find.byType(MaterialApp));

        expect(appWidget().themeMode, ThemeMode.system);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        );
        container
            .read(appThemeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await tester.pumpAndSettle();
        expect(appWidget().themeMode, ThemeMode.dark);

        container
            .read(appThemeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);
        await tester.pumpAndSettle();
        expect(appWidget().themeMode, ThemeMode.light);

        container
            .read(appThemeModeProvider.notifier)
            .setThemeMode(ThemeMode.system);
        await tester.pumpAndSettle();
        expect(appWidget().themeMode, ThemeMode.system);
      },
    );
  });
}

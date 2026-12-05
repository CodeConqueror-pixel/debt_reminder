import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_color_scheme.dart';
import 'app_component_themes.dart';
import 'app_typography.dart';

/// Manages the active [ThemeMode], defaulting to [ThemeMode.system].
///
/// Persistent theme preference storage will be connected when Settings
/// persistence is implemented (Phase 3 / T3.2).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Updates the active [ThemeMode] (`system`, `light`, or `dark`).
  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

/// Provides the active [ThemeMode] to [DebtReminderApp].
final appThemeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Material Design 3 theme builder for Debt Reminder.
abstract final class AppTheme {
  /// Returns the configured light [ThemeData].
  static ThemeData light() => _buildTheme(
    colorScheme: AppColorScheme.light,
    semanticColors: AppSemanticColors.light,
  );

  /// Returns the configured dark [ThemeData].
  static ThemeData dark() => _buildTheme(
    colorScheme: AppColorScheme.dark,
    semanticColors: AppSemanticColors.dark,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: AppTypography.textTheme(colorScheme),
      appBarTheme: AppComponentThemes.appBarTheme(colorScheme),
      cardTheme: AppComponentThemes.cardTheme(colorScheme),
      inputDecorationTheme: AppComponentThemes.inputDecorationTheme(
        colorScheme,
      ),
      filledButtonTheme: AppComponentThemes.filledButtonTheme(colorScheme),
      outlinedButtonTheme: AppComponentThemes.outlinedButtonTheme(colorScheme),
      textButtonTheme: AppComponentThemes.textButtonTheme(colorScheme),
      dialogTheme: AppComponentThemes.dialogTheme(colorScheme),
      dividerTheme: AppComponentThemes.dividerTheme(colorScheme),
      extensions: <ThemeExtension<dynamic>>[semanticColors],
    );
  }
}

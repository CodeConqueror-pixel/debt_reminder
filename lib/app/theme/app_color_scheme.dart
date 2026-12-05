import 'package:flutter/material.dart';

/// Semantic status color tokens extending Material 3 [ColorScheme] for
/// financial and campaign states.
@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  /// Creates semantic color tokens.
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.neutral,
    required this.onNeutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
  });

  /// Light mode semantic tokens.
  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    info: Color(0xFF1D4ED8),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDBEAFE),
    onInfoContainer: Color(0xFF1E3A8A),
    neutral: Color(0xFF475569),
    onNeutral: Color(0xFFFFFFFF),
    neutralContainer: Color(0xFFF1F5F9),
    onNeutralContainer: Color(0xFF1E293B),
  );

  /// Dark mode semantic tokens.
  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFBBF7D0),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFDE68A),
    info: Color(0xFF60A5FA),
    onInfo: Color(0xFF0F172A),
    infoContainer: Color(0xFF1E3A8A),
    onInfoContainer: Color(0xFFBFDBFE),
    neutral: Color(0xFF94A3B8),
    onNeutral: Color(0xFF0F172A),
    neutralContainer: Color(0xFF1E293B),
    onNeutralContainer: Color(0xFFE2E8F0),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  final Color neutral;
  final Color onNeutral;
  final Color neutralContainer;
  final Color onNeutralContainer;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? neutral,
    Color? onNeutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      neutral: neutral ?? this.neutral,
      onNeutral: onNeutral ?? this.onNeutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
      onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      onNeutral: Color.lerp(onNeutral, other.onNeutral, t)!,
      neutralContainer: Color.lerp(
        neutralContainer,
        other.neutralContainer,
        t,
      )!,
      onNeutralContainer: Color.lerp(
        onNeutralContainer,
        other.onNeutralContainer,
        t,
      )!,
    );
  }
}

/// Financial-business Material 3 color schemes for light and dark themes.
abstract final class AppColorScheme {
  /// Brand primary deep navy blue.
  static const Color primaryNavy = Color(0xFF12325B);

  /// Brand secondary teal.
  static const Color secondaryTeal = Color(0xFF0F766E);

  /// Light color scheme with soft neutral background and clean white surfaces.
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: primaryNavy,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD9E6F7),
    onPrimaryContainer: Color(0xFF0B2240),
    secondary: secondaryTeal,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCCFBF1),
    onSecondaryContainer: Color(0xFF0D4E49),
    tertiary: Color(0xFF334155),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFE2E8F0),
    onTertiaryContainer: Color(0xFF0F172A),
    error: Color(0xFFDC2626),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF7F1D1D),
    surface: Color(0xFFF5F7FA),
    onSurface: Color(0xFF0F172A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFEEF2F6),
    surfaceContainerHigh: Color(0xFFE5EBF1),
    surfaceContainerHighest: Color(0xFFDCE4EC),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFFCBD5E1),
    outlineVariant: Color(0xFFE2E8F0),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF1E293B),
    onInverseSurface: Color(0xFFF8FAFC),
    inversePrimary: Color(0xFFA9C7FF),
  );

  /// Dark color scheme with deep charcoal/navy surfaces.
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8AB4F8),
    onPrimary: Color(0xFF08203E),
    primaryContainer: Color(0xFF1B3B68),
    onPrimaryContainer: Color(0xFFD9E6F7),
    secondary: Color(0xFF5EEAD4),
    onSecondary: Color(0xFF062E2A),
    secondaryContainer: Color(0xFF134E4A),
    onSecondaryContainer: Color(0xFFCCFBF1),
    tertiary: Color(0xFF94A3B8),
    onTertiary: Color(0xFF0F172A),
    tertiaryContainer: Color(0xFF1E293B),
    onTertiaryContainer: Color(0xFFE2E8F0),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),
    surface: Color(0xFF0B1320),
    onSurface: Color(0xFFF1F5F9),
    surfaceContainerLowest: Color(0xFF080E18),
    surfaceContainerLow: Color(0xFF111C2E),
    surfaceContainer: Color(0xFF162338),
    surfaceContainerHigh: Color(0xFF1D2D46),
    surfaceContainerHighest: Color(0xFF253754),
    onSurfaceVariant: Color(0xFFCBD5E1),
    outline: Color(0xFF334155),
    outlineVariant: Color(0xFF1E293B),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF1F5F9),
    onInverseSurface: Color(0xFF0F172A),
    inversePrimary: primaryNavy,
  );
}

/// Convenience accessor for [AppSemanticColors] from [BuildContext].
extension AppThemeColorsX on BuildContext {
  /// Active semantic status colors for the current theme brightness.
  AppSemanticColors get semanticColors {
    return Theme.of(this).extension<AppSemanticColors>() ??
        (Theme.of(this).brightness == Brightness.dark
            ? AppSemanticColors.dark
            : AppSemanticColors.light);
  }
}

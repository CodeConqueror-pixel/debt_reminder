import 'package:flutter/painting.dart';

/// Consistent spacing, radius, and sizing tokens for Debt Reminder layouts.
abstract final class AppSpacing {
  /// Extra small spacing (4 dp).
  static const double xs = 4;

  /// Small spacing (8 dp).
  static const double sm = 8;

  /// Medium spacing (12 dp).
  static const double md = 12;

  /// Standard section/card spacing (16 dp).
  static const double lg = 16;

  /// Large spacing (24 dp).
  static const double xl = 24;

  /// Extra large spacing (32 dp).
  static const double xxl = 32;

  /// Minimum accessible touch target dimension (48 dp).
  static const double minTouchTarget = 48;

  /// Restrained corner radius for compact badges and inputs (8 dp).
  static const double radiusSm = 8;

  /// Standard corner radius for buttons and text fields (10 dp).
  static const double radiusMd = 10;

  /// Standard corner radius for business cards (12 dp).
  static const double radiusLg = 12;

  /// Corner radius for modal dialogs (16 dp).
  static const double radiusXl = 16;

  /// Standard RTL-safe screen horizontal/vertical padding.
  static const EdgeInsetsDirectional screenPadding = EdgeInsetsDirectional.all(
    lg,
  );

  /// Standard RTL-safe card content padding.
  static const EdgeInsetsDirectional cardPadding = EdgeInsetsDirectional.all(
    lg,
  );
}

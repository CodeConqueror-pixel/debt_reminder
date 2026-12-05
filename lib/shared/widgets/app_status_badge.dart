import 'package:flutter/material.dart';

import '../../app/theme/app_color_scheme.dart';
import '../../app/theme/app_spacing.dart';

/// Semantic tone variants for [AppStatusBadge].
enum AppStatusTone {
  /// Positive / delivered / valid outcome.
  success,

  /// Caution / pending / duplicate warning.
  warning,

  /// Failure / invalid / suppressed error.
  error,

  /// Active / in-progress informational state.
  info,

  /// Neutral / draft / paused state.
  neutral,
}

/// Compact semantic status badge backed by [AppSemanticColors] and [ColorScheme].
class AppStatusBadge extends StatelessWidget {
  /// Creates an [AppStatusBadge].
  const AppStatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  /// Localized status text.
  final String label;

  /// Semantic status color tone.
  final AppStatusTone tone;

  /// Optional leading status icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;

    final (Color bg, Color fg) = switch (tone) {
      AppStatusTone.success => (
        semantic.successContainer,
        semantic.onSuccessContainer,
      ),
      AppStatusTone.warning => (
        semantic.warningContainer,
        semantic.onWarningContainer,
      ),
      AppStatusTone.error => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
      AppStatusTone.info => (semantic.infoContainer, semantic.onInfoContainer),
      AppStatusTone.neutral => (
        semantic.neutralContainer,
        semantic.onNeutralContainer,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs + 1,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

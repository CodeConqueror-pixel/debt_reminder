import 'package:flutter/material.dart';

import '_button_content.dart';

/// Secondary action button built on Material 3 [OutlinedButton] with loading,
/// disabled, destructive, and expanded-width support.
class AppSecondaryButton extends StatelessWidget {
  /// Creates an [AppSecondaryButton].
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
    this.isDestructive = false,
  });

  /// Localized button label.
  final String label;

  /// Callback invoked on tap; when `null` or [isLoading] is `true`, the button is disabled.
  final VoidCallback? onPressed;

  /// Optional leading icon displayed when [isLoading] is `false`.
  final IconData? icon;

  /// Whether to show a loading spinner and block interaction.
  final bool isLoading;

  /// Whether the button stretches to fill available horizontal width.
  final bool isExpanded;

  /// Whether to style the foreground and border using [ColorScheme.error].
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final style = isDestructive
        ? OutlinedButton.styleFrom(
            foregroundColor: colorScheme.error,
            side: BorderSide(color: colorScheme.error),
          )
        : null;

    final button = OutlinedButton(
      style: style,
      onPressed: effectiveOnPressed,
      child: ButtonContent(
        label: label,
        isLoading: isLoading,
        spinnerColor: isDestructive
            ? colorScheme.error
            : colorScheme.onSurfaceVariant,
        icon: icon,
      ),
    );

    if (!isExpanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

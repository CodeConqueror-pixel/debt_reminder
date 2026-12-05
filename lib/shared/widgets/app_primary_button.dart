import 'package:flutter/material.dart';

import '_button_content.dart';

/// Primary action button built on Material 3 [FilledButton] with loading,
/// disabled, and expanded-width support.
class AppPrimaryButton extends StatelessWidget {
  /// Creates an [AppPrimaryButton].
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final button = FilledButton(
      onPressed: effectiveOnPressed,
      child: ButtonContent(
        label: label,
        isLoading: isLoading,
        spinnerColor: colorScheme.onSurfaceVariant,
        icon: icon,
      ),
    );

    if (!isExpanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

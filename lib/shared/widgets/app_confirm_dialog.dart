import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Standardized confirmation dialog supporting destructive and standard actions
/// with localized default buttons.
class AppConfirmDialog extends StatelessWidget {
  /// Creates an [AppConfirmDialog].
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel,
    this.cancelLabel,
    this.isDestructive = false,
    this.icon,
  });

  /// Dialog title.
  final String title;

  /// Dialog body message.
  final String message;

  /// Confirm button label; defaults to [AppLocalizations.actionConfirm].
  final String? confirmLabel;

  /// Cancel button label; defaults to [AppLocalizations.actionCancel].
  final String? cancelLabel;

  /// Styles the confirm button as destructive (`error` color).
  final bool isDestructive;

  /// Optional leading icon.
  final IconData? icon;

  /// Shows [AppConfirmDialog] and returns `true` only when explicitly confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
    IconData? icon,
    bool barrierDismissible = true,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        icon: icon,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    final confirmStyle = isDestructive
        ? FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          )
        : null;

    return AlertDialog(
      icon: icon != null
          ? Icon(
              icon,
              color: isDestructive ? colorScheme.error : colorScheme.primary,
            )
          : null,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel ?? l10n.actionCancel),
        ),
        FilledButton(
          style: confirmStyle,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? l10n.actionConfirm),
        ),
      ],
    );
  }
}

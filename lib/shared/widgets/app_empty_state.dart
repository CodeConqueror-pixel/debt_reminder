import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import 'app_primary_button.dart';

/// Standardized RTL-aware empty state view with optional primary CTA button.
class AppEmptyState extends StatelessWidget {
  /// Creates an [AppEmptyState].
  const AppEmptyState({
    super.key,
    this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  /// Optional heading; defaults to localized [AppLocalizations.stateEmpty].
  final String? title;

  /// Optional supporting explanation text.
  final String? message;

  /// Visual icon displayed above [title].
  final IconData icon;

  /// Optional CTA button label; shown when [onAction] is also provided.
  final String? actionLabel;

  /// Optional CTA callback.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final effectiveTitle = title ?? l10n.stateEmpty;

    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(
              effectiveTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

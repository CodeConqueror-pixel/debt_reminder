import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_secondary_button.dart';

/// Temporary bootstrap placeholder screen for Phase 1/2 verification.
///
/// The actual dashboard UI will be implemented in Phase 3 (T3.1).
class DashboardPlaceholderScreen extends StatelessWidget {
  /// Creates the minimal dashboard placeholder screen.
  const DashboardPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.bootstrapReadyMessage, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.lg),
              AppSecondaryButton(
                label: l10n.openDesignSystemPreview,
                icon: Icons.palette_outlined,
                onPressed: () =>
                    context.pushNamed(AppRoutes.designSystemPreviewName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

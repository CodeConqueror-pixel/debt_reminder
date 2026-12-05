import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/app_primary_button.dart';
import '../../shared/widgets/app_secondary_button.dart';
import '../../shared/widgets/app_section_header.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/app_text_field.dart';
import '../app.dart';
import 'app_spacing.dart';
import 'app_theme.dart';

/// Isolated development screen showcasing the Debt Reminder Material 3 design
/// system, theme modes, Arabic RTL / English LTR switching, and shared widgets.
class DesignSystemPreviewScreen extends ConsumerWidget {
  /// Creates a [DesignSystemPreviewScreen].
  const DesignSystemPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.designSystemPreviewTitle)),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          AppSectionHeader(title: l10n.themeModeLabel),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                label: Text(l10n.themeDark),
              ),
            ],
            selected: <ThemeMode>{themeMode},
            onSelectionChanged: (selection) {
              ref
                  .read(appThemeModeProvider.notifier)
                  .setThemeMode(selection.first);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(title: l10n.languageSwitchLabel),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<String>(
            segments: [
              ButtonSegment<String>(
                value: 'ar',
                label: Text(l10n.languageArabic),
              ),
              ButtonSegment<String>(
                value: 'en',
                label: Text(l10n.languageEnglish),
              ),
            ],
            selected: <String>{locale.languageCode},
            onSelectionChanged: (selection) {
              ref
                  .read(appLocaleProvider.notifier)
                  .setLocale(Locale(selection.first));
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          AppSectionHeader(title: l10n.previewButtonsSection),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppPrimaryButton(
                      label: l10n.actionConfirm,
                      icon: Icons.check_rounded,
                      onPressed: () {},
                    ),
                    AppPrimaryButton(
                      label: l10n.previewLoadingButton,
                      isLoading: true,
                      onPressed: () {},
                    ),
                    AppPrimaryButton(label: l10n.previewDisabledButton),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppSecondaryButton(
                      label: l10n.actionCancel,
                      onPressed: () {},
                    ),
                    AppSecondaryButton(
                      label: l10n.actionDelete,
                      icon: Icons.delete_outline_rounded,
                      isDestructive: true,
                      onPressed: () {},
                    ),
                    AppSecondaryButton(
                      label: l10n.previewLoadingButton,
                      isLoading: true,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppSectionHeader(
            title: l10n.previewInputsSection,
            subtitle: l10n.previewCardSubtitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.previewCardTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  labelText: l10n.previewSampleNameLabel,
                  hintText: l10n.previewSampleNameHint,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  labelText: l10n.previewSamplePhoneLabel,
                  hintText: l10n.previewSamplePhoneHint,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  labelText: l10n.previewSampleAmountLabel,
                  hintText: l10n.previewSampleAmountHint,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textDirection: TextDirection.ltr,
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppSectionHeader(title: l10n.previewBadgesSection),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppStatusBadge(
                  label: l10n.statusSuccess,
                  tone: AppStatusTone.success,
                  icon: Icons.check_circle_outline_rounded,
                ),
                AppStatusBadge(
                  label: l10n.statusWarning,
                  tone: AppStatusTone.warning,
                  icon: Icons.schedule_rounded,
                ),
                AppStatusBadge(
                  label: l10n.statusError,
                  tone: AppStatusTone.error,
                  icon: Icons.error_outline_rounded,
                ),
                AppStatusBadge(
                  label: l10n.statusInfo,
                  tone: AppStatusTone.info,
                  icon: Icons.sync_rounded,
                ),
                AppStatusBadge(
                  label: l10n.statusNeutral,
                  tone: AppStatusTone.neutral,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppSectionHeader(title: l10n.previewStatesSection),
          const SizedBox(height: AppSpacing.sm),
          const AppCard(child: AppLoadingIndicator()),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: AppEmptyState(actionLabel: l10n.navImports, onAction: () {}),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(child: AppErrorState(onRetry: () {})),
          const SizedBox(height: AppSpacing.xl),
          AppSectionHeader(title: l10n.previewDialogSection),
          const SizedBox(height: AppSpacing.sm),
          AppPrimaryButton(
            label: l10n.previewShowDialogButton,
            icon: Icons.chat_bubble_outline_rounded,
            isExpanded: true,
            onPressed: () async {
              final confirmed = await AppConfirmDialog.show(
                context,
                title: l10n.previewConfirmDialogTitle,
                message: l10n.previewConfirmDialogMessage,
                confirmLabel: l10n.actionStartSending,
                icon: Icons.send_rounded,
              );
              if (!context.mounted || !confirmed) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.previewDialogConfirmed)),
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/app/app.dart';
import 'package:debt_reminder/features/dashboard/presentation/dashboard_placeholder_screen.dart';
import 'package:debt_reminder/l10n/app_localizations.dart';

void main() {
  group('Localization & RTL', () {
    testWidgets('defaults to Arabic locale with RTL directionality', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(DashboardPlaceholderScreen));
      final l10n = AppLocalizations.of(context);

      expect(Localizations.localeOf(context), const Locale('ar'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(l10n.appTitle, 'تذكير الديون');
      expect(l10n.navDashboard, 'لوحة التحكم');
      expect(l10n.navCustomers, 'العملاء');
      expect(l10n.navDebts, 'الديون');
      expect(l10n.navImports, 'استيراد إكسل');
      expect(l10n.navMessages, 'الرسائل');
      expect(l10n.navCampaigns, 'الحملات');
      expect(l10n.navHistory, 'السجل');
      expect(l10n.navReports, 'التقارير');
      expect(l10n.navSettings, 'الإعدادات');
      expect(l10n.actionConfirm, 'تأكيد');
      expect(l10n.validationPhoneInvalid, 'رقم الهاتف غير صالح');
    });

    testWidgets('switches to English locale with LTR directionality', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      container.read(appLocaleProvider.notifier).setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(DashboardPlaceholderScreen));
      final l10n = AppLocalizations.of(context);

      expect(Localizations.localeOf(context), const Locale('en'));
      expect(Directionality.of(context), TextDirection.ltr);
      expect(l10n.appTitle, 'Debt Reminder');
      expect(l10n.navDashboard, 'Dashboard');
      expect(l10n.navImports, 'Import Excel');
      expect(l10n.actionStartSending, 'Start Sending');
      expect(l10n.validationAmountInvalid, 'Invalid monetary amount');
    });

    test('ignores unsupported locales safely', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(appLocaleProvider.notifier).setLocale(const Locale('fr'));
      expect(container.read(appLocaleProvider), const Locale('ar'));
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/app/app.dart';
import 'package:debt_reminder/features/dashboard/presentation/dashboard_placeholder_screen.dart';
import 'package:debt_reminder/l10n/app_localizations.dart';

void main() {
  testWidgets('DebtReminderApp bootstraps in Arabic RTL with GoRouter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(DashboardPlaceholderScreen), findsOneWidget);

    final context = tester.element(find.byType(DashboardPlaceholderScreen));
    final l10n = AppLocalizations.of(context);
    expect(l10n.localeName, 'ar');
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text(l10n.appTitle), findsOneWidget);
    expect(find.text(l10n.bootstrapReadyMessage), findsOneWidget);
  });
}

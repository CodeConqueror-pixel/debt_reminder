import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/app/app.dart';
import 'package:debt_reminder/app/router/app_router.dart';
import 'package:debt_reminder/app/router/app_routes.dart';
import 'package:debt_reminder/features/dashboard/presentation/dashboard_placeholder_screen.dart';

void main() {
  group('AppRouter', () {
    test('provides dashboard as the initial location', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(appRouterProvider);
      expect(
        router.routeInformationProvider.value.uri.toString(),
        AppRoutes.dashboardPath,
      );
    });

    testWidgets('renders localized error screen for unknown routes', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: DebtReminderApp()));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardPlaceholderScreen), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      container.read(appRouterProvider).go('/unknown-route');
      await tester.pumpAndSettle();

      expect(find.text('الصفحة غير موجودة: /unknown-route'), findsOneWidget);
    });
  });
}

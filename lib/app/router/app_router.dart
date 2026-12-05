import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/dashboard_placeholder_screen.dart';
import '../../l10n/app_localizations.dart';
import '../theme/design_system_preview_screen.dart';
import 'app_routes.dart';

/// Provides the centralized [GoRouter] instance for the application.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.dashboardPath,
    routes: [
      GoRoute(
        path: AppRoutes.dashboardPath,
        name: AppRoutes.dashboardName,
        builder: (context, state) => const DashboardPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.designSystemPreviewPath,
        name: AppRoutes.designSystemPreviewName,
        builder: (context, state) => const DesignSystemPreviewScreen(),
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.routeNotFound(state.uri.toString()),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    },
  );
});

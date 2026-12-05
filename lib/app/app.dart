import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Manages the active application [Locale], defaulting to Arabic (`ar`).
class AppLocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('ar');

  /// Updates the active application locale when supported.
  void setLocale(Locale locale) {
    final isSupported = AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
    if (isSupported) {
      state = Locale(locale.languageCode);
    }
  }
}

/// Provides the current application [Locale] (defaults to Arabic `ar` / RTL).
final appLocaleProvider = NotifierProvider<AppLocaleNotifier, Locale>(
  AppLocaleNotifier.new,
);

/// Root widget configuring Riverpod, GoRouter, localization, and Material 3 theme.
class DebtReminderApp extends ConsumerWidget {
  /// Creates the root Debt Reminder application widget.
  const DebtReminderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

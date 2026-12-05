# Project Context — Debt Reminder

## 1. Project Identity & Purpose
- **Name**: Debt Reminder
- **Type**: Automated Debt Reminder Application (**NOT** an accounting system).
- **Target Platform**: Android only (`android/`).
- **Primary Language**: Arabic (RTL).
- **Purpose**: Help businesses import customer debt lists from Excel/CSV files, review and validate records, compose personalized Arabic message templates, confirm campaigns, and automate delivery via WhatsApp and SMS with progress monitoring and exportable reports.

## 2. Technology Stack & Exact Verified Versions
- **Flutter**: `3.38.9` (channel `stable`, revision `67323de285`)
- **Dart**: `3.10.8` (stable, `windows_x64`)
- **DevTools**: `2.51.1`
- **Dependencies (`pubspec.yaml`)**:
  - `flutter` (SDK)
  - `flutter_localizations` (SDK)
  - `cupertino_icons: ^1.0.8`
  - `flutter_riverpod: ^3.3.2`
  - `go_router: ^17.5.0`
  - `intl: ^0.20.2`
  - `decimal: ^3.2.7`
  - `phone_numbers_parser: ^9.2.4`
- **Dev Dependencies (`pubspec.yaml`)**:
  - `flutter_test` (SDK)
  - `flutter_lints: ^6.0.0`
- **Android Build Config (`android/app/build.gradle.kts`)**:
  - `namespace` / `applicationId`: `com.example.debt_reminder` (template default)
  - Java / Kotlin JVM target: `17`
  - `compileSdk` / `minSdk` / `targetSdk`: Flutter Gradle plugin defaults (`flutter.*`)
- **Backend Stack (Proposed / Not Yet Implemented)**: Python 3.12+, FastAPI, PostgreSQL 16+, Redis 7+, async background worker.

## 3. Current Architecture
- **Modular Feature-First Flutter Foundation**:
  - `lib/main.dart` initializes `ProviderScope` and `DebtReminderApp`.
  - `lib/l10n/` contains `app_ar.arb` (template), `app_en.arb`, and generated `AppLocalizations` (`flutter gen-l10n`, `l10n.yaml`).
  - `lib/app/` contains `DebtReminderApp`, `appLocaleProvider` (`app.dart`, Arabic `ar` RTL default with `en` LTR support), centralized `GoRouter` (`router/app_router.dart`, `router/app_routes.dart`), and the Material 3 design system (`theme/app_color_scheme.dart`, `theme/app_spacing.dart`, `theme/app_typography.dart`, `theme/app_component_themes.dart`, `theme/app_theme.dart` with `appThemeModeProvider`, plus isolated `theme/design_system_preview_screen.dart`).
  - `lib/core/` contains `AppConfig` (`config/app_config.dart`), `AppConstants` (`constants/app_constants.dart`), `AppException` (`errors/app_exception.dart`), and verified domain utilities (`utils/phone_number_result.dart`, `utils/phone_number_normalizer.dart`, `utils/money.dart`, `utils/money_parser.dart`).
  - `lib/features/` contains feature-first `data/`, `domain/`, `presentation/` directories for `dashboard`, `customers`, `debts`, `imports`, `messaging`, `campaigns`, `history`, `reports`, and `settings` (with localized `DashboardPlaceholderScreen` at `'/'`).
  - `lib/shared/` contains `widgets/` (`AppPrimaryButton`, `AppSecondaryButton`, `AppTextField`, `AppCard`, `AppSectionHeader`, `AppStatusBadge`, `AppEmptyState`, `AppLoadingIndicator`, `AppErrorState`, `AppConfirmDialog`) and `models/`.
- **Target Architecture**: Decoupled Flutter Android client + FastAPI/PostgreSQL/Redis backend (documented in `docs/SYSTEM_ARCHITECTURE.md`).

## 4. Implemented Features
- **Application Bootstrap & Modular Architecture (`T1.1`)**: `ProviderScope`, `DebtReminderApp` (`MaterialApp.router`), centralized `GoRouter` (`appRouterProvider`), non-secret `AppConfig`, `AppConstants`, `AppException`, and `DashboardPlaceholderScreen`.
- **Arabic RTL Localization & Core Domain Utilities (`T1.2`)**: Official `flutter_localizations` + `intl` + `gen-l10n` (`ar` default RTL, `en` LTR), `PhoneNumberNormalizer` (`phone_numbers_parser`, default region `'YE'`, E.164 normalization, original input preservation, invalid vs. ambiguous detection), and `Money`/`MoneyParser` (`decimal`, Arabic-Indic digits & separators, zero `double` usage, currency separation, explicit rounding).
- **Material Design 3 Theme & Shared RTL UI Kit (`T2.1`)**: Financial-business navy/teal Light & Dark `ColorScheme`, `AppSemanticColors` (`ThemeExtension`), `AppTypography`, `AppSpacing`, `AppComponentThemes`, `appThemeModeProvider` (`ThemeMode.system`/`light`/`dark`), 10 reusable RTL-aware shared widgets, and isolated `/dev/design-system` preview screen.
- **Business Features**: Not yet implemented (responsive navigation shell, dashboard, Excel import, customers, debts, messaging, campaigns, history, reports, and settings remain pending).

## 5. Current Development Phase
- **Completed**: **PHASE 0** (Initialization) and **PHASE 1** (Architecture and Flutter Foundation — `T1.1`, `T1.2`).
- **Active Phase**: **PHASE 2** (UI Design System and Navigation — `T2.1` verified).

## 6. Database Status
- **Not Implemented**. PostgreSQL schema (`businesses`, `users`, `customers`, `import_batches`, `debt_records`, `message_templates`, `campaigns`, `campaign_messages`, `message_attempts`, `suppression_list`) is designed in `docs/DATABASE_DESIGN.md` and scheduled for Phase 7.

## 7. Backend Status
- **Not Implemented**. Python/FastAPI + PostgreSQL + Redis + background worker architecture is evaluated and documented in `docs/SYSTEM_ARCHITECTURE.md` and scheduled for Phases 7–8.

## 8. WhatsApp Integration Status
- **Not Implemented**. Planned for Phase 9 using the **official Meta WhatsApp Business Cloud API** and signature-verified webhooks (`X-Hub-Signature-256`). Unofficial automation/scraping is strictly prohibited.

## 9. SMS Integration Status
- **Not Implemented**. Planned for Phase 10 behind an independent `SmsProviderPort` adapter supporting Arabic UCS-2 encoding, pending a formal Yemen carrier/provider availability evaluation (`T10.1`). Direct Android SIM bulk SMS will NOT be assumed or used.

## 10. Important Technical Decisions
- `TD-001`: Android-only Flutter client, Arabic RTL primary UI.
- `TD-002`: Decoupled backend (Python + FastAPI + PostgreSQL + Redis + Worker) required for reliability, webhooks, and secret protection.
- `TD-003`: Official Meta WhatsApp Business Cloud API only.
- `TD-004`: Provider-agnostic SMS adapter gated on Yemen provider evaluation.
- `TD-005`: Strict decimal precision (no IEEE 754 `double` for money) and string-first phone parsing preserving leading zeros and `+` prefixes.
- `TD-006`: No auto-send on Excel import; explicit confirmation, idempotency keys, and separation of provider acceptance from true delivery.
- `TD-007`: Adopted `flutter_riverpod: ^3.3.2` for centralized, testable state management and dependency injection.
- `TD-008`: Adopted `go_router: ^17.5.0` for centralized declarative named routing; deferred `file_picker`, `excel`, and `flutter_secure_storage` until their implementation tasks.
- `TD-009`: Adopted `flutter_localizations` + `intl: ^0.20.2` + `flutter gen-l10n` (`l10n.yaml`, `app_ar.arb` template, `ar` default RTL, `en` LTR).
- `TD-010`: Adopted `phone_numbers_parser: ^9.2.4` wrapped by `PhoneNumberNormalizer` (`YE` default region, pre-parse character/multi-number guards, E.164 normalization, ambiguous prefix/multi-number classification).
- `TD-011`: Adopted `decimal: ^3.2.7` wrapped by `Money` & `MoneyParser` (string/int construction only, zero `double`, strict grouping/ambiguous separator rejection, explicit-only rounding).
- `TD-012`: Implemented financial-business Material 3 theme (`AppColorScheme` deep navy `#12325B` + teal `#0F766E`, `AppSemanticColors` extension, flat bordered cards, 48 dp touch targets, `appThemeModeProvider` without persistence until Phase 3).

## 11. Known Errors & Limitations
- `KI-001`: Default `com.example.debt_reminder` applicationId, English manifest label, and debug release signing in Android config.
- `KI-002`: Backend, PostgreSQL, Redis, and provider credentials do not exist yet.
- `KI-003`: Yemen-compatible SMS provider not yet evaluated/selected.
- `KI-005`: `MoneyParser` rejects European dot-thousands/comma-decimal (`1.500,25`) and irregular comma grouping (`1,23,456` or `1,50`) as ambiguous until explicit locale-override import options are added if needed.
- `KI-006`: Theme mode (`appThemeModeProvider`) and locale (`appLocaleProvider`) are in-memory until Settings persistence is implemented in Phase 3 (`T3.2`).

## 12. Last Verified Working State
- Verified on **2026-12-05** (after `T2.1`):
  - `flutter gen-l10n` -> Exit code `0`
  - `dart format lib test` -> Formatted 40 files (0 changed)
  - `flutter analyze` -> `No issues found! (ran in 1.0s)`
  - `flutter test` -> `00:02 +45: All tests passed!` (8 test files including `app_theme_test.dart` and `shared_widgets_test.dart`)

## 13. Exact Next Development Task
- **`T2.2` — Application Navigation & Main Shell** (see `project_memory/NEXT_TASKS.md`).

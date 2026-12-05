# Known Issues & Limitations — Debt Reminder

Track active technical issues, environment gaps, and unresolved risks here.

---

## Active Issues

### KI-001: Default Android Application ID & Debug Release Signing
- **Severity**: Medium (Release Blocker for Phase 12; acceptable during development)
- **Location**: `android/app/build.gradle.kts` (`applicationId = "com.example.debt_reminder"`, `signingConfigs.getByName("debug")` on `release`), `android/app/src/main/AndroidManifest.xml` (`android:label="debt_reminder"`).
- **Description**: The project currently uses the default Flutter template application ID (`com.example.debt_reminder`), English manifest label, and debug signing config for release builds.
- **Resolution Plan**: Update `applicationId`, Arabic/localized `android:label`, and release signing configuration before production distribution (Phase 1 / Phase 12).

### KI-002: Backend, Database, and Messaging Providers Not Yet Provisioned
- **Severity**: Info / Architectural Dependency
- **Description**: No backend repository/directory (`backend/`), PostgreSQL instance, Redis broker, Meta WhatsApp Business Cloud API credentials, or Yemen SMS gateway account exist yet.
- **Resolution Plan**: Backend foundation is scheduled for Phase 7, messaging engine for Phase 8, Meta WhatsApp Cloud API for Phase 9, and Yemen SMS provider evaluation & adapter for Phase 10.

### KI-003: Yemen SMS Provider Selection Unresolved
- **Severity**: Medium (Blocks Phase 10 implementation)
- **Description**: An SMS gateway with reliable termination across Yemeni carriers (Yemen Mobile, Sabafon, YOU, Y), Arabic UCS-2 support, and API/DLR support has not yet been evaluated or selected.
- **Resolution Plan**: Conduct formal provider evaluation in task `T10.1` prior to implementing `SmsProviderPort`.

### KI-005: Strict Grouping Assumption in `MoneyParser`
- **Severity**: Low (Intentional safety guardrail; may affect European-formatted spreadsheets)
- **Location**: `lib/core/utils/money_parser.dart`
- **Description**: `MoneyParser` accepts standard 3-digit comma grouping (`1,500`, `1,234,567.89`) and rejects comma-decimal or irregular grouping (`1,50`, `1.500,25`, `1,23,456`) as `ambiguousSeparator`.
- **Resolution Plan**: Keep strict rejection by default; if future users import European-formatted CSVs, add an explicit user-selected number-format option in Phase 4 (`T4.2`) rather than guessing silently.

### KI-006: In-Memory ThemeMode & Locale State
- **Severity**: Info (Expected until Phase 3 Settings persistence)
- **Location**: `lib/app/theme/app_theme.dart` (`appThemeModeProvider`), `lib/app/app.dart` (`appLocaleProvider`)
- **Description**: Theme mode and locale selections apply dynamically at runtime but are not yet persisted across app restarts.
- **Resolution Plan**: Wire persistence to local settings storage during Phase 3 (`T3.2`).

---

## Resolved Issues

### KI-004: Default Counter Template Code Still Present (`RESOLVED` in `T1.1` on 2026-12-05)
- **Resolution**: Replaced the default counter demo in `lib/main.dart` and `test/widget_test.dart` with `ProviderScope`, `DebtReminderApp`, centralized `GoRouter`, and `DashboardPlaceholderScreen`.

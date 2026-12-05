# Technical Decisions — Debt Reminder

All significant architectural, technology, and integration decisions are recorded here with rationale and status.

---

## TD-001: Target Platform — Android Only (Flutter / Dart)
- **Date**: 2026-12-05
- **Status**: Approved (Baseline Requirement)
- **Decision**: Build the mobile client exclusively for **Android** using **Flutter 3.38.9 / Dart 3.10.8**, with Arabic (`ar`) RTL as the primary language and Material Design 3 UI.
- **Rationale**: Matches project scope and existing scaffold (`android/` present; no iOS/desktop/web targets). Reduces platform divergence and QA surface.

## TD-002: Decoupled Backend Architecture (Evaluated Stack: Python + FastAPI + PostgreSQL + Redis + Worker)
- **Date**: 2026-12-05
- **Status**: Proposed / Evaluated (Implementation scheduled in Phase 7)
- **Decision**: Execute campaign queuing, retries, rate limiting, webhook ingestion, and third-party provider calls on a dedicated backend rather than directly from the Android device. Recommended stack: Python 3.12+, FastAPI, PostgreSQL 16+, Redis 7+, and an async worker (`ARQ` preferred for native FastAPI/asyncio alignment, to be finalized at Phase 7/8 entry).
- **Rationale**:
  1. Android background execution restrictions (Doze/OEM battery killers) make multi-hundred message campaigns unreliable on-device.
  2. Meta WhatsApp Cloud API requires a public HTTPS webhook endpoint for real delivery statuses (`sent`, `delivered`, `read`, `failed`).
  3. Storing WhatsApp/SMS API secrets inside an Android APK exposes credentials to extraction.
  4. PostgreSQL `NUMERIC(18, 2)` and `UNIQUE` idempotency constraints guarantee financial precision and prevent duplicate sending.

## TD-003: Official Meta WhatsApp Business Cloud API Only
- **Date**: 2026-12-05
- **Status**: Approved (Architectural Guardrail)
- **Decision**: Integrate WhatsApp exclusively via the official Meta WhatsApp Business Cloud API (`POST /{phone-number-id}/messages` + signed webhooks).
- **Rationale**: Unofficial WhatsApp Web automation, scraping, or accessibility UI clicking violates terms of service, causes account bans, and lacks reliable delivery receipts.

## TD-004: Independent SMS Provider Adapter (Yemen Availability Gate)
- **Date**: 2026-12-05
- **Status**: Approved (Provider selection pending Phase 10 evaluation)
- **Decision**: Abstract SMS behind a provider-agnostic backend port (`SmsProviderPort`) supporting Arabic UCS-2/UTF-16 encoding and safe retries. Do NOT rely on Android SIM-based bulk SMS. Defer concrete provider selection until a formal availability, carrier coverage (Yemen Mobile, Sabafon, YOU, Y), and DLR reliability evaluation is completed in Phase 10 (`T10.1`).
- **Rationale**: Direct Android SIM bulk SMS is unreliable and restricted; Yemeni telecom delivery varies significantly across aggregators.

## TD-005: Financial & Phone Data Integrity Rules
- **Date**: 2026-12-05
- **Status**: Approved
- **Decision**:
  - Never represent debt amounts using IEEE 754 binary floating-point (`double`/`float`). Use exact decimal representations (`Decimal` / integer minor units / `NUMERIC(18, 2)` / JSON decimal strings).
  - Parse Excel/CSV phone cells as strings before numeric coercion so leading zeros (`07...`) and `+` international prefixes are preserved, normalizing to E.164 (`+967...` default).
- **Rationale**: Prevents silent rounding errors on customer balances and corrupted phone numbers during spreadsheet import.

## TD-006: Explicit Confirmation & Delivery Semantics
- **Date**: 2026-12-05
- **Status**: Approved
- **Decision**:
  - File import MUST NEVER trigger outbound messages automatically.
  - Campaigns require explicit user confirmation (`draft -> confirmed -> running`).
  - Provider HTTP acceptance (`200`/`202`) is recorded as `accepted`, never `delivered`. `delivered`/`read`/`failed` transitions occur only via verified webhooks or status queries.
  - Every `(campaign_id, debt_record_id, channel)` message uses a unique idempotency key.
- **Rationale**: Prevents accidental bulk messaging, duplicate sends on retry, and misleading delivery reports.

## TD-007: State Management & DI — `flutter_riverpod` (`^3.3.2`)
- **Date**: 2026-12-05
- **Status**: Approved & Installed (`T1.1`)
- **Decision**: Adopt `flutter_riverpod: ^3.3.2` as the centralized state management and dependency injection layer (`ProviderScope`, `ConsumerWidget`, `Provider`).
- **Rationale**: Compile-safe dependency wiring without `BuildContext` coupling, clean separation of UI from business logic, straightforward provider overrides for unit/widget testing, and verified compatibility with Flutter `3.38.9` / Dart `3.10.8`.

## TD-008: Declarative Routing — `go_router` (`^17.5.0`) & Deferred Packages
- **Date**: 2026-12-05
- **Status**: Approved & Installed (`T1.1`)
- **Decision**: Adopt `go_router: ^17.5.0` exposed via `appRouterProvider` with centralized `AppRoutes` constants. Defer `intl` and `decimal` to `T1.2`, `file_picker` and `excel` to Phase 4 (`T4.1`), and `flutter_secure_storage` to Phase 7 (`T7.4`).
- **Rationale**: `go_router` supports named routes, nested/shell navigation (`StatefulShellRoute` in Phase 2), and keeps navigation separate from business logic. Deferring unused dependencies avoids premature bloat while keeping `pubspec.yaml` aligned with actual implemented features.

## TD-009: Localization Architecture — `flutter_localizations`, `intl` (`^0.20.2`), `gen-l10n`
- **Date**: 2026-12-05
- **Status**: Approved & Implemented (`T1.2`)
- **Decision**: Use Flutter's official `gen-l10n` (`l10n.yaml` generating `lib/l10n/app_localizations.dart` from `app_ar.arb` template and `app_en.arb`), wired via `appLocaleProvider` defaulting to `Locale('ar')`.
- **Rationale**: `Locale('ar')` automatically activates Flutter's `Directionality.rtl` across Material/Widgets/Cupertino delegates without manual widget reversal, keeps Arabic as the default commercial language while allowing English (`en` LTR) switching in future settings, and eliminates hardcoded UI strings.

## TD-010: Phone Normalization — `phone_numbers_parser` (`^9.2.4`) with Pre-Parse Guards
- **Date**: 2026-12-05
- **Status**: Approved & Implemented (`T1.2`)
- **Decision**: Adopt pure-Dart `phone_numbers_parser: ^9.2.4` inside `PhoneNumberNormalizer` (`normalizePhoneNumber`), defaulting to `YE` (`+967`), wrapped with explicit pre-parse guards for directional marks, Arabic-Indic digits, invalid characters (preventing silent letter stripping), multiple numbers per cell, and missing international prefixes.
- **Rationale**: Libphonenumber metadata accurately validates international and Yemeni mobile/fixed-line patterns without native plugins, while pre-parse guards distinguish clearly invalid inputs from ambiguous inputs (`ambiguousMissingCountryPrefix`, `ambiguousMultipleNumbers`) and preserve `originalInput` verbatim.

## TD-011: Exact Financial Arithmetic — `decimal` (`^3.2.7`), `Money`, and Strict `MoneyParser`
- **Date**: 2026-12-05
- **Status**: Approved & Implemented (`T1.2`)
- **Decision**: Adopt `decimal: ^3.2.7` inside immutable `Money` (currency-independent, `YER` default, throwing `ArgumentError` on cross-currency operations) and `MoneyParser` (converting Arabic-Indic digits/separators, accepting strict 3-digit comma grouping, rejecting ambiguous separators such as `1,50` or `1.500,25`, and forbidding `double` conversion including in string formatting). Rounding is explicit-only via `Money.round` (`halfUp`, `floor`, `ceil`, `truncate`).
- **Rationale**: Prevents IEEE 754 binary floating-point precision loss, protects against silent misinterpretation of ambiguous Excel separators, and prevents accidental cross-currency arithmetic.

## TD-012: Financial-Business Material 3 Design System & Theme Management
- **Date**: 2026-12-05
- **Status**: Approved & Implemented (`T2.1`)
- **Decision**: Adopt a dedicated financial-business `ColorScheme` (Primary Deep Navy `#12325B` light / `#8AB4F8` dark, Secondary Teal `#0F766E` light / `#5EEAD4` dark, soft neutral `#F5F7FA` & white `#FFFFFF` light surfaces, deep charcoal/navy `#0B1320` & `#111C2E` dark surfaces), `AppSemanticColors` (`ThemeExtension`), flat `1px`-bordered cards (elevation `0`), restrained radii (`8–16 dp`), minimum `48 dp` button height, platform Arabic typography with `FontFeature.tabularFigures()` helper (no external font download), and Riverpod `appThemeModeProvider` (`ThemeMode.system` default).
- **Rationale**: Avoids cluttered gradients/shadows, guarantees consistent light/dark contrast for business operators, and defers theme persistence cleanly to Settings (`T3.2`).

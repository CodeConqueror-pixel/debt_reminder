# Development Roadmap — Debt Reminder

This roadmap defines the 13 incremental phases (Phase 0 through Phase 12) for building **Debt Reminder**. Each phase has explicit tasks, subtasks, dependencies, acceptance criteria, and verification tests. No phase may be marked complete until all acceptance criteria are verified against the actual codebase.

---

## PHASE 0: Project Initialization and Documentation
- **Status**: `VERIFIED`
- **Dependencies**: Existing Flutter workspace
- **Tasks**:
  - `T0.1` (`VERIFIED`) Inspect existing Flutter workspace, `pubspec.yaml`, `lib/`, `android/`, `test/`, and SDK versions.
  - `T0.2` (`VERIFIED`) Initialize `project_memory/`, `docs/`, `prompts/`, and `README.md`.
  - `T0.3` (`VERIFIED`) Run baseline `flutter analyze` and `flutter test` checks and record verified initial state.
- **Acceptance Criteria**:
  - All documentation files exist and reflect factual repository state.
  - `ROADMAP.md`, `NEXT_TASKS.md`, `NEW_SESSION_PROMPT.md`, and `TASK_EXECUTION_PROMPT.md` are populated.
  - Baseline Flutter checks pass.
- **Tests**: `flutter analyze`, `flutter test`.

---

## PHASE 1: Architecture and Flutter Foundation
- **Status**: `VERIFIED`
- **Dependencies**: Phase 0 (`VERIFIED`)
- **Tasks**:
  - `T1.1` (`VERIFIED`) Establish modular feature-first folder structure under `lib/` (`app/`, `core/`, `features/`, `shared/`), adopt `flutter_riverpod` (`^3.3.2`) and `go_router` (`^17.5.0`), configure `ProviderScope` + centralized router + non-secret `AppConfig`.
  - `T1.2` (`VERIFIED`) Configure Arabic RTL `MaterialApp.router` (`Locale('ar')`, `flutter_localizations`, `intl`, `gen-l10n`, `en` secondary) and implement core domain utilities (`PhoneNumberNormalizer` with `phone_numbers_parser: ^9.2.4` and `Money`/`MoneyParser` with `decimal: ^3.2.7`).
- **Acceptance Criteria**:
  - Clean modular scaffold compiles with zero analyzer issues.
  - App boots in Arabic RTL mode.
  - Core phone & decimal utilities have passing unit tests.
- **Tests**: Unit tests for phone normalizer & decimal parser; smoke widget test for RTL `MaterialApp`.

---

## PHASE 2: UI Design System and Navigation
- **Status**: `IN_PROGRESS`
- **Dependencies**: Phase 1 (`VERIFIED`)
- **Tasks**:
  - `T2.1` (`VERIFIED`) Create Material Design 3 Light & Dark theme (`AppColorScheme`, `AppSemanticColors`, `AppTypography`, `AppSpacing`, `AppComponentThemes`, `appThemeModeProvider`), 10 reusable RTL-aware shared components under `lib/shared/widgets/`, and isolated `/dev/design-system` preview screen.
  - `T2.2` (`TODO`) Implement responsive Android navigation shell (`NavigationBar` / `NavigationRail`) with `StatefulShellRoute` connecting placeholder pages for primary destinations.
- **Acceptance Criteria**:
  - Consistent Material 3 RTL components across all screen widths.
  - Shared widgets pass widget tests in RTL layout.
- **Tests**: Widget tests verifying RTL directionality, confirmation dialog callbacks, and empty/error states.

---

## PHASE 3: Dashboard and Main Screens
- **Status**: `TODO`
- **Dependencies**: Phase 2
- **Tasks**:
  - `T3.1` Implement Dashboard screen (KPI cards: total debtors, total pending reminders, active campaign progress, recent delivery summary, quick action buttons).
  - `T3.2` Implement Settings screen skeleton (business profile, default country code `+967`, currency, backend endpoint configuration, suppression list entry point).
  - `T3.3` Implement Sending History & Campaigns hub navigation shell.
- **Acceptance Criteria**:
  - Dashboard renders cleanly with loading, empty, populated, and error states via repository interfaces (mocked/local until Phase 7).
- **Tests**: Widget tests for Dashboard states and Settings form validation.

---

## PHASE 4: Excel Import and Validation
- **Status**: `TODO`
- **Dependencies**: Phase 2
- **Tasks**:
  - `T4.1` Implement Android file picker for `.xlsx` and `.csv` files and UTF-8 / Windows-1256 decoding.
  - `T4.2` Build spreadsheet parser preserving string phone cells (leading zeros, `+` prefixes) and exact decimal amounts.
  - `T4.3` Build Arabic & English header auto-detector + manual column mapping UI (Name, Phone, Amount, optional Currency/Due Date/Reference).
  - `T4.4` Build validation & deduplication engine (missing fields, invalid phones, non-positive amounts, duplicate phones) + pre-import preview & error row report.
- **Acceptance Criteria**:
  - Importing does NOT trigger any message sending.
  - Leading zeros, `+967` prefixes, Arabic-Indic digits, and decimal cents are preserved accurately.
  - Invalid rows are clearly highlighted and exportable/viewable.
- **Tests**: Comprehensive unit tests covering `.xlsx`/`.csv` fixtures, Arabic headers, malformed phones, decimal precision, and duplicate detection; widget test for column mapping flow.

---

## PHASE 5: Customer and Debt Management
- **Status**: `TODO`
- **Dependencies**: Phase 3, Phase 4
- **Tasks**:
  - `T5.1` Implement Customer directory screen (search, filter, consent status, opt-out/suppression toggle with audit reason).
  - `T5.2` Implement Debt Records screen (filter by status `open`/`reminded`/`resolved`, batch provenance, mark resolved).
  - `T5.3` Connect confirmed Excel import commit flow to Customer & Debt repositories.
- **Acceptance Criteria**:
  - Suppressed customers remain blocked across subsequent imports.
  - Financial amounts display with exact precision.
- **Tests**: Unit tests for repository filtering/suppression rules; widget tests for Customer and Debt list screens.

---

## PHASE 6: Message Templates
- **Status**: `TODO`
- **Dependencies**: Phase 2
- **Tasks**:
  - `T6.1` Build Template model & placeholder engine (`{{customer_name}}`, `{{amount}}`, `{{currency}}`, `{{due_date}}`, `{{reference}}`).
  - `T6.2` Implement Template management UI (create/edit SMS templates, configure WhatsApp approved template metadata, live Arabic preview).
  - `T6.3` Implement SMS UCS-2/GSM-7 character & segment counter so operators see exact SMS part count before dispatch.
- **Acceptance Criteria**:
  - Missing/unknown placeholders are caught before campaign confirmation.
  - Arabic SMS segment counts match standard UCS-2 rules (70 chars single / 67 chars concatenated).
- **Tests**: Unit tests for template interpolation, missing placeholder detection, and UCS-2 segment math; widget test for template editor preview.

---

## PHASE 7: Backend and Database
- **Status**: `TODO`
- **Dependencies**: Phase 1 (API contract alignment)
- **Tasks**:
  - `T7.1` Initialize Python + FastAPI backend service (`backend/`), config/env validation, structured logging with PII masking.
  - `T7.2` Provision PostgreSQL schema & Alembic migrations (`businesses`, `users`, `customers`, `import_batches`, `debt_records`, `message_templates`, `campaigns`, `campaign_messages`, `message_attempts`, `suppression_list`).
  - `T7.3` Implement JWT authentication, RBAC, tenant isolation, and core CRUD endpoints (`/imports/commit`, `/customers`, `/debts`, `/templates`, `/suppression-list`).
  - `T7.4` Wire Flutter HTTP client (`Dio`/token refresh/secure storage) to backend APIs with integration tests.
- **Acceptance Criteria**:
  - Migrations apply cleanly; all CRUD endpoints enforce tenant isolation and HTTPS-ready auth.
  - PII is masked in server logs.
- **Tests**: `pytest` suite for auth, tenant isolation, `NUMERIC` precision, and import commit transactions.

---

## PHASE 8: Automated Messaging Engine
- **Status**: `TODO`
- **Dependencies**: Phase 6, Phase 7
- **Tasks**:
  - `T8.1` Set up Redis + background worker (ARQ/Dramatiq/Celery finalized in `TECHNICAL_DECISIONS.md`) and persistent `campaign_messages` dispatcher.
  - `T8.2` Implement Campaign lifecycle endpoints & Flutter Campaign Wizard (select debts -> template -> channel -> preview -> explicit Confirm & Start Sending).
  - `T8.3` Implement idempotency guard, distributed rate limiter, suppression pre-dispatch re-check, exponential backoff retries, and pause/resume/cancel controls.
  - `T8.4` Implement live Campaign Monitor UI in Flutter (real-time status counts, per-recipient breakdown).
- **Acceptance Criteria**:
  - Retries or worker restarts never send duplicate messages for the same idempotency key.
  - API acceptance (`accepted`) is strictly separated from `delivered`.
  - Pause/resume halts and resumes queued dispatch accurately.
- **Tests**: Backend integration tests for idempotency, pause/resume, retry backoff, and suppression enforcement; Flutter widget tests for Campaign Confirmation & Monitor screens.

---

## PHASE 9: WhatsApp Cloud API Integration
- **Status**: `TODO`
- **Dependencies**: Phase 8
- **Tasks**:
  - `T9.1` Implement official Meta WhatsApp Business Cloud API adapter (approved template message payload builder, secure backend token config).
  - `T9.2` Implement Meta webhook endpoints (`GET` challenge verification, `POST` `X-Hub-Signature-256` verification, status mapping `sent`/`delivered`/`read`/`failed`).
  - `T9.3` Map Meta error codes (e.g., invalid number, template mismatch, rate limit) to retryable vs. permanent failures.
- **Acceptance Criteria**:
  - Zero unofficial automation/scraping.
  - Webhook signature verification rejects tampered requests (`401`/`403`).
  - Delivery states update accurately from webhook callbacks.
- **Tests**: Unit & integration tests using official Meta Graph API & webhook JSON fixtures.

---

## PHASE 10: SMS Provider Integration (Yemen-Compatible)
- **Status**: `TODO`
- **Dependencies**: Phase 8
- **Tasks**:
  - `T10.1` **Yemen SMS Provider Evaluation**: Research and document candidate SMS gateways supporting Yemeni carriers (Yemen Mobile, Sabafon, YOU, Y), Arabic UTF-16/UCS-2, delivery receipts, and API reliability in `TECHNICAL_DECISIONS.md`.
  - `T10.2` Implement `SmsProviderPort` and concrete adapter for the approved provider.
  - `T10.3` Implement SMS delivery status webhook/polling handler, retry classification, and Arabic encoding verification.
- **Acceptance Criteria**:
  - Provider selection is explicitly documented and approved before implementation.
  - Arabic SMS payloads dispatch cleanly and classify permanent vs. temporary provider failures safely.
- **Tests**: Mocked provider HTTP & webhook tests; encoding/length validation tests.

---

## PHASE 11: Reports and History
- **Status**: `TODO`
- **Dependencies**: Phase 8, Phase 9, Phase 10
- **Tasks**:
  - `T11.1` Implement Sending History screen (campaign archive + searchable message attempt log).
  - `T11.2` Implement Reports screen (channel comparison, delivery/failure rates, failure reason breakdown).
  - `T11.3` Implement Report Export (CSV/Excel UTF-8 with BOM for Arabic Excel compatibility) and Android share/save flow.
- **Acceptance Criteria**:
  - Exported Arabic CSV/Excel reports open cleanly without garbled Arabic text.
  - Counts match database `campaign_messages` records exactly.
- **Tests**: Backend export unit tests; Flutter widget/unit tests for report aggregation and export formatting.

---

## PHASE 12: Testing, Security, and Deployment
- **Status**: `TODO`
- **Dependencies**: Phases 1–11
- **Tasks**:
  - `T12.1` End-to-end integration test suite across Android app and backend staging environment.
  - `T12.2` Security audit (secrets scan, Android manifest/network security config check, PII log audit, RBAC & webhook verification audit).
  - `T12.3` Android release build configuration (ProGuard/R8, signing setup, app icon & Arabic display name) and backend containerization/deployment runbook verification.
- **Acceptance Criteria**:
  - All unit, widget, integration, and backend tests pass.
  - Security checklist verified with zero critical/high findings.
  - Signed release APK/AAB builds cleanly.
- **Tests**: Full `flutter test`, `flutter analyze`, `pytest`, release build smoke test.

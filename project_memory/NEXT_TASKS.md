# Next Tasks Queue — Debt Reminder

This file is the authoritative prioritized task queue. Follow `prompts/TASK_EXECUTION_PROMPT.md` when picking up the next task.

**Statuses**: `TODO` | `IN_PROGRESS` | `BLOCKED` | `DONE` | `VERIFIED`

---

## Immediate Next Task

### T2.2 — Application Navigation & Main Shell
- **Phase**: Phase 2 (UI Design System and Navigation)
- **Priority**: P0 (Critical Path)
- **Status**: `TODO`
- **Dependencies**: `T2.1` (`VERIFIED`)
- **Description**:
  Build the responsive Android navigation shell (`NavigationBar` on phones, `NavigationRail` on tablets) with `StatefulShellRoute` in `GoRouter` and localized placeholder views for the primary application destinations (Dashboard, Excel Import, Customers & Debts, Campaigns & Reports, Settings).
- **Expected Files**:
  - `lib/app/router/app_router.dart`
  - `lib/app/router/app_routes.dart`
  - `lib/shared/widgets/app_shell.dart`
  - `test/app/navigation_shell_test.dart`
- **Acceptance Criteria**:
  1. Smooth switching across primary Arabic RTL destinations.
  2. Responsive layout switches appropriately between `NavigationBar` and `NavigationRail` at tablet width breakpoints.
- **Required Tests**:
  - Widget tests for phone and tablet viewport widths and RTL navigation behavior.

---

## Upcoming Queue (Prioritized)

### T3.1 — Dashboard Screen & Repository Contracts
- **Phase**: Phase 3 (Dashboard and Main Screens)
- **Priority**: P1
- **Status**: `TODO`
- **Dependencies**: `T2.2`
- **Description**:
  Define abstract dashboard/summary repository interfaces and build the Arabic RTL Dashboard screen showing KPI cards, recent campaign summary, quick actions, and loading/empty/error states.
- **Expected Files**:
  - `lib/features/dashboard/...`
  - `test/features/dashboard/...`
- **Acceptance Criteria**:
  1. Dashboard supports loading, empty, populated, and error states without hardcoded mock coupling in UI widgets.
- **Required Tests**:
  - Widget tests covering all 4 UI states.

---

### T3.2 — Settings Screen Skeleton (Business Defaults & Backend Config)
- **Phase**: Phase 3 (Dashboard and Main Screens)
- **Priority**: P2
- **Status**: `TODO`
- **Dependencies**: `T2.2`
- **Description**:
  Implement the Settings screen allowing configuration of default country code (`+967`), default currency (`YER`), business display name, and backend API URL (non-secret config only).
- **Expected Files**:
  - `lib/features/settings/...`
  - `test/features/settings/...`
- **Acceptance Criteria**:
  1. Settings persist locally via non-sensitive storage and validate country code / URL formats.
- **Required Tests**:
  - Unit & widget tests for settings validation and persistence.

---

### T4.1 — Excel & CSV File Picker and Raw Cell Parser
- **Phase**: Phase 4 (Excel Import and Validation)
- **Priority**: P1
- **Status**: `TODO`
- **Dependencies**: `T1.2`, `T2.2`
- **Description**:
  Implement file picking for `.xlsx` and `.csv` (UTF-8 and Windows-1256 Arabic encoding) and extract raw rows while preserving string phone values and exact decimal representations.
- **Expected Files**:
  - `lib/features/excel_import/data/...`
  - `test/features/excel_import/...`
- **Acceptance Criteria**:
  1. `.xlsx` and Arabic `.csv` files parse without corrupting Arabic text, leading zeros, or decimal cents.
- **Required Tests**:
  - Unit tests using synthetic `.xlsx` and `.csv` byte fixtures.

---

### T4.2 — Arabic/English Column Auto-Mapper, Validation Engine & Preview UI
- **Phase**: Phase 4 (Excel Import and Validation)
- **Priority**: P1
- **Status**: `TODO`
- **Dependencies**: `T4.1`
- **Description**:
  Build column auto-detection + manual column mapping UI, row validation (missing values, invalid phones, invalid amounts, duplicate records), pre-import preview screen, and invalid-row report. Must NEVER auto-send messages.
- **Expected Files**:
  - `lib/features/excel_import/domain/...`
  - `lib/features/excel_import/presentation/...`
  - `test/features/excel_import/...`
- **Acceptance Criteria**:
  1. Manual column override works for arbitrary column positions.
  2. Duplicate phones and invalid rows are flagged clearly prior to import commit.
- **Required Tests**:
  - Unit tests for validation/deduplication rules and widget tests for mapping/preview UI.

---

### Backlog Summary (Phases 5–12 — Detailed upon phase entry)
- **Phase 5 (`T5.1`–`T5.3`)**: Customer directory, suppression/opt-out management, Debt records screen, import commit flow.
- **Phase 6 (`T6.1`–`T6.3`)**: Arabic message templates, placeholder validation, SMS UCS-2 segment counter, WhatsApp template metadata.
- **Phase 7 (`T7.1`–`T7.4`)**: Python + FastAPI backend, PostgreSQL schema & migrations, JWT auth/RBAC, Flutter API integration.
- **Phase 8 (`T8.1`–`T8.4`)**: Redis + worker queue, Campaign creation/confirmation wizard, idempotency, rate limits, retries, pause/resume, live monitor.
- **Phase 9 (`T9.1`–`T9.3`)**: Official Meta WhatsApp Business Cloud API adapter & signed webhook handler.
- **Phase 10 (`T10.1`–`T10.3`)**: Yemen SMS provider evaluation (`T10.1`), `SmsProviderPort` adapter, DLR webhook/polling & Arabic encoding checks.
- **Phase 11 (`T11.1`–`T11.3`)**: Sending history, campaign analytics reports, UTF-8 BOM CSV/Excel report export.
- **Phase 12 (`T12.1`–`T12.3`)**: End-to-end tests, security/PII audit, Android release signing & deployment verification.

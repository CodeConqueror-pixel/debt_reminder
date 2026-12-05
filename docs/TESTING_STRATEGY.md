# Testing Strategy — Debt Reminder

## 1. Quality Philosophy
Every module must be verifiable through automated tests before a task or phase is marked `VERIFIED`. Do not rely solely on manual UI clicking for financial parsing, phone validation, template rendering, idempotency, or queue retries.

---

## 2. Flutter / Dart Test Pyramid

| Layer | Scope | Tools | Target Coverage |
| :--- | :--- | :--- | :--- |
| **Unit Tests** | Phone normalizer, Decimal amount parser, Excel/CSV column mapper, duplicate detector, template variable interpolation, SMS segment counter | `flutter_test` | High (100% of parsing/validation edge cases) |
| **Widget Tests** | Arabic RTL layout rendering, loading/empty/error states, confirmation dialogs, column mapping UI | `flutter_test` | Key screens & shared widgets |
| **Integration Tests** | End-to-end import preview -> campaign confirmation -> mock API flow | `integration_test` | Critical user journeys |
| **Static Analysis** | Lint rules, formatting, null-safety | `flutter analyze`, `dart format` | Zero errors/warnings |

### Critical Client Edge Cases to Test
- Phone numbers with leading zeros (`0771234567`), `00967...`, `+967...`, Arabic-Indic digits (`٠٧٧...`), spaces/dashes, invalid characters, incomplete digits, and ambiguous inputs (missing `+`/`00` international prefix or multiple numbers in one cell).
- Excel numeric cells accidentally formatted as scientific notation or trailing `.0` (Phase 4).
- Financial precision (`0.1 + 0.2 == 0.3`, `12500.75`, `1,250.50`, Arabic-Indic numerals & separators `١٬٥٠٠٫٥٠`, ambiguous separator rejection `1,50` / `1.500,25`, cross-currency rejection, explicit rounding modes, and large sums without float drift).
- UTF-8 BOM and Windows-1256 Arabic CSV files (Phase 4).
- Duplicate phones within one file and across sheets (Phase 4).
- Localization & Directionality (`ar` default RTL vs `en` LTR switching).
- Theme & Shared RTL UI Kit (`AppTheme.light()`, `AppTheme.dark()`, `appThemeModeProvider` switching, minimum 48dp button targets, loading/disabled button states, RTL/LTR `AppTextField`, semantic `AppStatusBadge` tones, localized state views, `AppConfirmDialog` true/false flows, and `DesignSystemPreviewScreen`).

---

## 3. Backend Test Pyramid (Phase 7+)

| Layer | Scope | Tools |
| :--- | :--- | :--- |
| **Unit Tests** | Template rendering, idempotency key generation, rate-limiter logic, retry backoff, webhook signature verification | `pytest` |
| **API / Integration Tests** | Auth, tenant isolation, import commit transactions, campaign state transitions (`draft -> confirmed -> running -> paused -> completed`) | `pytest` + `httpx` + test PostgreSQL/Redis |
| **Provider Contract Tests** | Mocked Meta WhatsApp Cloud API responses & webhook payloads; mocked SMS gateway payloads & UCS-2 encoding assertions | `pytest` + `respx` / fixtures |

---

## 4. Verification Gate per Task
Before marking any task `DONE` or `VERIFIED`:
1. Run `flutter analyze` (zero issues).
2. Run `flutter test` (all relevant unit/widget tests pass without skipped assertions).
3. Record exact command output and test counts in `TASK_HISTORY.md` / `CURRENT_STATUS.md`.

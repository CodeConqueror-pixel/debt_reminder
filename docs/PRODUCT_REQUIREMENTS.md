# Product Requirements Document (PRD) — Debt Reminder

## 1. Product Vision & Scope
**Debt Reminder** is an Android-only mobile application (with a dedicated backend service) built for businesses to automate customer debt reminder communications via **WhatsApp** and **SMS**.

- **Primary Language**: Arabic (RTL-first interface and messaging).
- **Target Platform**: Android only (Flutter/Dart frontend).
- **Explicit Non-Goal**: Debt Reminder is **NOT an accounting, invoicing, or general ledger system**. It does not manage double-entry bookkeeping, tax calculations, inventory, or payment processing ledgers. Its sole domain is importing customer debt lists, managing reminder campaigns, sending personalized reminders reliably, and reporting delivery outcomes.

---

## 2. Target Users & Primary Workflow
Business owners, credit controllers, and collections staff who track customer balances in spreadsheets (Excel/CSV) and need a reliable, auditable, and professional way to notify customers.

### End-to-End User Journey
1. **Import File**: Select an `.xlsx`, `.xls`, or `.csv` file from Android storage.
2. **Map & Validate**: Review auto-detected or manually mapped columns (customer name, phone number, debt amount, optional currency/due date/reference). Inspect validation errors, missing fields, invalid phone numbers, and duplicates.
3. **Confirm Import**: Approve valid records into the customer & debt dataset without triggering any messages.
4. **Select/Author Template**: Choose or create a personalized Arabic message template with variables (e.g., `{{customer_name}}`, `{{amount}}`, `{{currency}}`).
5. **Select Channel**: Choose **WhatsApp** (Meta Business Cloud API) or **SMS** (configured Yemen-compatible provider).
6. **Preview & Confirm Campaign**: Inspect rendered personalized messages for sample/all recipients, check suppression/opt-out exclusions, and explicitly press **Confirm & Start Sending**.
7. **Monitor Progress**: Track queued, sent, delivered, read (where supported), and failed counts in real time; pause or resume campaigns as needed.
8. **Review & Export**: Inspect per-recipient outcomes and export campaign delivery reports (CSV/PDF/Excel).

---

## 3. Core Functional Modules (Planned)
1. **Dashboard**: High-level summary of active campaigns, recent delivery metrics, total pending reminders, and quick actions.
2. **Excel/CSV Import**: File picker, encoding/sheet detection, Arabic & English column recognition, manual mapping, phone normalization, decimal-safe amount parsing, pre-import preview, and error row reporting.
3. **Customer Management**: Customer directory, normalized E.164 phone numbers, consent status, and opt-out/suppression flag.
4. **Debt Records**: Imported debt items linked to customers, preserving exact numeric precision and import batch provenance.
5. **Message Templates**: Reusable Arabic templates with placeholder validation, character/SMS segment estimation, and WhatsApp approved template mapping.
6. **Campaign Management**: Campaign creation wizard, recipient selection, channel selection, message preview, explicit confirmation gate, and pause/resume controls.
7. **WhatsApp Sending**: Official Meta WhatsApp Business Cloud API dispatch using approved templates and webhook delivery updates.
8. **SMS Sending**: Independent provider adapter supporting Arabic UCS-2 encoding, error classification, and Yemen network compatibility.
9. **Sending Queue**: Persistent backend queue with rate limiting, idempotency keys, exponential backoff retries, and dead-letter handling.
10. **Sending History**: Chronological audit log of all campaigns and individual message attempts.
11. **Reports**: Campaign summary metrics, failure breakdowns, and exportable reports.
12. **Settings**: Business profile, default country code (e.g., `+967` for Yemen), backend connection settings, suppression list management, and language/theme preferences.

---

## 4. Detailed Functional Requirements

### 4.1 Excel & CSV Import Requirements
- Support `.xlsx` and `.csv` (UTF-8 / Windows-1256 Arabic CSV handling).
- Recognize common Arabic headers (e.g., `الاسم`, `اسم العميل`, `رقم الهاتف`, `الجوال`, `المبلغ`, `الدين`, `الرصيد`) as well as English equivalents.
- Provide manual column mapping UI when headers are ambiguous or missing.
- **Phone Number Integrity**:
  - Read phone cells as text/strings before numeric coercion to preserve leading zeros (`07...`) and `+` prefixes.
  - Validate against configurable country rules (default Yemen `+967` / 9-digit mobile prefixes `70, 71, 73, 77, 78` or international E.164).
- **Financial Precision**:
  - Parse amounts using exact decimal representation (`Decimal` / integer minor units). Never use binary floating-point (`double`/`float`) for monetary storage or formatting.
- **Validation & Deduplication**:
  - Flag missing names, invalid phone formats, non-positive or unparseable amounts, and duplicate phone numbers within the same file.
  - Display a pre-import summary (valid rows, warning rows, invalid rows) and downloadable/viewable error report.
- **Safety Rule**: Importing a file MUST NEVER send messages automatically.

### 4.2 Automated Messaging Engine Requirements
- **Explicit Dispatch Gate**: Campaigns enter `DRAFT` -> `CONFIRMED` -> `RUNNING` only after explicit user confirmation.
- **Idempotency**: Every `(campaign_id, debt_record_id, channel)` message item carries a unique idempotency key so retries or worker crashes never double-send.
- **Delivery Semantics**: Provider HTTP `200`/`202` acceptance is recorded as `ACCEPTED_BY_PROVIDER` (or `SENT`), **never** as `DELIVERED`. `DELIVERED` / `FAILED` transitions occur only via verified webhooks or provider status polling.
- **Opt-Out & Suppression**: Customers on the suppression list or without consent are excluded before queuing and double-checked at worker dispatch time.
- **Controls**: Pause, resume, and cancel remaining unsent items in a running campaign.

---

## 5. Non-Functional Requirements
- **Localization & RTL**: Full Arabic RTL layout (`Directionality.rtl`), Arabic typography, clear numeric formatting.
- **Design System**: Clean Material Design 3 UI with loading, empty, error, and confirmation states.
- **Reliability**: Backend-driven queue resilient to Android app closure, network drops, or device sleep.
- **Security**: HTTPS-only transport, authenticated API access, all WhatsApp/SMS credentials stored exclusively on the backend, minimal PII in logs.

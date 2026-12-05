# API Documentation — Debt Reminder

> **Status**: Contract Draft (Backend planned for Phase 7; integrations in Phases 8–10).

## 1. Conventions
- **Base URL**: `https://<api-domain>/api/v1` (HTTPS mandatory in staging/production).
- **Content-Type**: `application/json; charset=utf-8` (UTF-8 required for Arabic text).
- **Authentication**: `Authorization: Bearer <access_token>` (JWT with short-lived access + refresh flow).
- **Financial Amounts**: Serialized as decimal strings (e.g., `"15000.50"`) to avoid JSON floating-point precision loss.
- **Phone Numbers**: E.164 format (`"+967771234567"`).
- **Idempotency**: Mutating dispatch endpoints accept `Idempotency-Key` header.

---

## 2. Planned Endpoint Groups

### 2.1 Authentication & Health
- `GET /health` — Service & dependency readiness (DB, Redis).
- `POST /auth/login` — Authenticate business user, issue access/refresh tokens.
- `POST /auth/refresh` — Rotate refresh token.
- `POST /auth/logout` — Revoke current refresh session.

### 2.2 Imports & Validation
- `POST /imports/commit` — Commit validated Excel/CSV rows (parsed & previewed in app) into `import_batches`, `customers`, and `debt_records`. Does **not** trigger sending.
- `GET /imports` — List past import batches with summary counts.
- `GET /imports/{batch_id}` — Fetch batch metadata and validation report.

### 2.3 Customers & Suppression
- `GET /customers` — Paginated, searchable customer list (`?q=`, `?suppressed=`).
- `POST /customers/{id}/suppress` — Add customer phone to suppression list (`reason`).
- `DELETE /customers/{id}/suppress` — Remove suppression (audited action).
- `GET /suppression-list` — View suppressed numbers.

### 2.4 Debt Records
- `GET /debts` — Filterable debt records (`?status=open`, `?batch_id=`).
- `PATCH /debts/{id}` — Update status (e.g., mark `resolved` when customer pays outside the app so they are excluded from future reminders).

### 2.5 Message Templates
- `GET /templates` — List WhatsApp & SMS templates.
- `POST /templates` — Create SMS template or register WhatsApp template metadata.
- `PATCH /templates/{id}` — Update draft template.
- `POST /templates/preview` — Render template with sample/selected customer debt values and compute SMS segment count.

### 2.6 Campaigns & Automated Sending Engine
- `POST /campaigns` — Create `draft` campaign from selected debt IDs, template, and channel (`whatsapp` | `sms`).
- `GET /campaigns/{id}/preview` — Return recipient eligibility summary (eligible, suppressed, missing variables) and sample rendered messages.
- `POST /campaigns/{id}/confirm` — Explicit confirmation gate; transitions `draft` -> `confirmed`, snapshots `campaign_messages` with idempotency keys, and enqueues work.
- `POST /campaigns/{id}/pause` — Pause remaining queued messages.
- `POST /campaigns/{id}/resume` — Resume paused campaign.
- `POST /campaigns/{id}/cancel` — Cancel remaining unsent items.
- `GET /campaigns/{id}` — Live campaign progress counters (`total`, `queued`, `accepted`, `delivered`, `read`, `failed`, `suppressed`).
- `GET /campaigns/{id}/messages` — Paginated per-recipient status & failure details.

### 2.7 Reports
- `GET /reports/summary` — Aggregate metrics over date ranges and channels.
- `GET /reports/campaigns/{id}/export?format=csv|xlsx` — Export delivery report.

### 2.8 Provider Webhooks (Publicly Reachable, Signature-Verified)
- `GET /webhooks/whatsapp` — Meta webhook verification challenge.
- `POST /webhooks/whatsapp` — Meta status updates (`sent`, `delivered`, `read`, `failed`), verified via `X-Hub-Signature-256`.
- `POST /webhooks/sms/{provider}` — SMS DLR callbacks (provider-signature/token verified).

---

## 3. Standard Error Envelope
```json
{
  "error": {
    "code": "CAMPAIGN_NOT_CONFIRMED",
    "message": "يجب تأكيد الحملة قبل بدء الإرسال",
    "details": {}
  }
}
```

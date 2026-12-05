# Security & Privacy Guidelines — Debt Reminder

## 1. Data Sensitivity Classification
Customer names, phone numbers, and debt balances constitute **sensitive personal and financial business data**. Unauthorized disclosure, accidental bulk dispatch, or unencrypted storage presents legal, reputational, and financial risk.

---

## 2. Security Controls (Mandatory)

### 2.1 Transport & Authentication
- **HTTPS Only**: All production communication between the Flutter Android app and FastAPI backend MUST use TLS 1.2+ (HTTPS). Cleartext HTTP traffic must remain disabled in Android release builds.
- **Backend Authentication**: Token-based authentication (JWT access + rotating refresh tokens). Tokens on Android stored exclusively in `flutter_secure_storage` (EncryptedSharedPreferences / Keystore).
- **Access Control**: Every API query and mutation must scope strictly to the authenticated user's `business_id` (tenant isolation) and role (`owner`, `operator`, `viewer`).

### 2.2 Secret & Credential Management
- **Zero Secrets in APK**: Meta WhatsApp Access Tokens, App Secrets, SMS API Keys, and Database credentials MUST reside exclusively on the backend (environment variables / secret manager).
- Never commit `.env`, API keys, keystores, or sample customer files containing real PII to Git.

### 2.3 Anti-Spam, Consent & Suppression
- **Explicit Confirmation**: No campaign may start automatically upon file import.
- **Consent & Opt-Out**: Maintain per-business suppression list (`suppression_list` + `customers.is_suppressed`). Suppressed numbers are blocked both at campaign preview and immediately before worker dispatch.
- **Duplicate Prevention**: Enforce unique idempotency keys per `(campaign_id, debt_record_id, channel)` in PostgreSQL so retries never send duplicate reminders.

### 2.4 Minimal PII Logging & Auditability
- Application and server logs must **mask phone numbers** (e.g., `+96777****567`) and omit debt amounts and customer names in debug logs.
- Audit log critical actions: file imports, campaign confirmations, campaign pauses/cancellations, suppression changes, and report exports.

### 2.5 Webhook Verification
- Meta WhatsApp webhooks MUST verify `X-Hub-Signature-256` HMAC-SHA256 using the Meta App Secret before processing status updates.
- SMS webhooks MUST verify provider signature/HMAC or secret token.

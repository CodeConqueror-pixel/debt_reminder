# Database Design — Debt Reminder

> **Status**: Design Specification (Not yet implemented; backend planned for Phase 7).

## 1. Design Principles
- **Database Engine**: PostgreSQL 16+.
- **Monetary Precision**: Store all amounts as `NUMERIC(18, 2)` (or configurable currency precision) paired with ISO 4217 currency code (`YER`, `SAR`, `USD`, etc.). Never use `FLOAT` or `REAL`.
- **Phone Normalization**: Store `phone_e164` (`VARCHAR(20)`) as the canonical key alongside `raw_phone` for auditability.
- **Idempotency & Auditability**: Enforce database-level `UNIQUE` constraints on idempotency keys and record immutable status transition logs.
- **Soft Suppression**: Never silently re-enable an opted-out customer during subsequent Excel imports.

---

## 2. Core Entity-Relationship Overview

```text
users / businesses 1──* import_batches 1──* debt_records *──1 customers
                                                  │              │
                                                  │              ▼
campaigns *──1 message_templates                  │      suppression_list
    │                                             │
    └────1──* campaign_messages *─────────────────┘
                    │
                    └──1──* message_attempts
```

---

## 3. Planned Tables

### 3.1 `businesses` (Tenant / Account)
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | Primary identifier |
| `name` | `VARCHAR(200)` | `NOT NULL` | Business display name |
| `default_country_code` | `VARCHAR(8)` | `NOT NULL DEFAULT '+967'` | Default dialing prefix |
| `default_currency` | `VARCHAR(8)` | `NOT NULL DEFAULT 'YER'` | Default currency |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.2 `users`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `email` / `phone` | `VARCHAR(160)` | `UNIQUE, NOT NULL` | Login identifier |
| `password_hash` | `TEXT` | `NOT NULL` | Argon2id / bcrypt hash |
| `role` | `VARCHAR(32)` | `NOT NULL` | `owner`, `operator`, `viewer` |
| `is_active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.3 `customers`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `full_name` | `VARCHAR(200)` | `NOT NULL` | Arabic/Unicode supported |
| `phone_e164` | `VARCHAR(20)` | `NOT NULL` | Unique per `business_id` |
| `raw_phone_last_seen` | `VARCHAR(40)` | | Original string from last import |
| `consent_status` | `VARCHAR(32)` | `NOT NULL DEFAULT 'unknown'` | `granted`, `unknown`, `revoked` |
| `is_suppressed` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Blocks all outbound reminders |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.4 `import_batches`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `uploaded_by` | `UUID` | `FK -> users.id` | |
| `file_name` | `VARCHAR(255)` | `NOT NULL` | Original Excel/CSV filename |
| `total_rows` | `INTEGER` | `NOT NULL` | |
| `valid_rows` | `INTEGER` | `NOT NULL` | |
| `invalid_rows` | `INTEGER` | `NOT NULL` | |
| `duplicate_rows` | `INTEGER` | `NOT NULL` | |
| `validation_report_json` | `JSONB` | | Row-level error summary |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.5 `debt_records`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `customer_id` | `UUID` | `FK -> customers.id` | |
| `import_batch_id` | `UUID` | `FK -> import_batches.id, NULL` | Provenance |
| `external_ref` | `VARCHAR(100)` | `NULL` | Invoice/reference from sheet |
| `amount` | `NUMERIC(18, 2)` | `NOT NULL CHECK (amount > 0)` | Exact decimal |
| `currency` | `VARCHAR(8)` | `NOT NULL` | |
| `due_date` | `DATE` | `NULL` | Optional |
| `status` | `VARCHAR(32)` | `NOT NULL DEFAULT 'open'` | `open`, `reminded`, `resolved`, `archived` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.6 `message_templates`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `name` | `VARCHAR(120)` | `NOT NULL` | |
| `channel` | `VARCHAR(16)` | `NOT NULL` | `whatsapp`, `sms` |
| `body` | `TEXT` | `NOT NULL` | Arabic template with `{{variables}}` |
| `wa_template_name` | `VARCHAR(128)` | `NULL` | Meta approved template name |
| `wa_language_code` | `VARCHAR(16)` | `NULL` | e.g., `ar` |
| `wa_approval_status` | `VARCHAR(32)` | `NULL` | `pending`, `approved`, `rejected` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.7 `campaigns`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `template_id` | `UUID` | `FK -> message_templates.id` | |
| `name` | `VARCHAR(160)` | `NOT NULL` | |
| `channel` | `VARCHAR(16)` | `NOT NULL` | `whatsapp`, `sms` |
| `status` | `VARCHAR(24)` | `NOT NULL` | `draft`, `confirmed`, `running`, `paused`, `completed`, `cancelled`, `failed` |
| `confirmed_by` | `UUID` | `FK -> users.id, NULL` | Explicit confirmation audit |
| `confirmed_at` | `TIMESTAMPTZ` | `NULL` | |
| `started_at` | `TIMESTAMPTZ` | `NULL` | |
| `completed_at` | `TIMESTAMPTZ` | `NULL` | |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.8 `campaign_messages`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `campaign_id` | `UUID` | `FK -> campaigns.id` | |
| `customer_id` | `UUID` | `FK -> customers.id` | |
| `debt_record_id` | `UUID` | `FK -> debt_records.id` | |
| `idempotency_key` | `VARCHAR(128)` | `UNIQUE, NOT NULL` | Prevents duplicate send |
| `recipient_phone` | `VARCHAR(20)` | `NOT NULL` | Snapshot at confirmation |
| `rendered_body` | `TEXT` | `NOT NULL` | Snapshot of personalized text |
| `status` | `VARCHAR(32)` | `NOT NULL` | `queued`, `sending`, `accepted`, `delivered`, `read`, `failed`, `suppressed`, `cancelled` |
| `provider_message_id` | `VARCHAR(160)` | `NULL` | Indexed for webhook lookup |
| `failure_reason` | `TEXT` | `NULL` | Sanitized error message |
| `retry_count` | `INTEGER` | `NOT NULL DEFAULT 0` | |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.9 `message_attempts`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `campaign_message_id` | `UUID` | `FK -> campaign_messages.id` | |
| `attempt_number` | `INTEGER` | `NOT NULL` | |
| `provider_name` | `VARCHAR(64)` | `NOT NULL` | `meta_whatsapp`, `<sms_provider>` |
| `request_id` | `VARCHAR(128)` | `NULL` | Correlation ID |
| `http_status` | `INTEGER` | `NULL` | |
| `provider_status` | `VARCHAR(64)` | `NULL` | |
| `error_code` | `VARCHAR(64)` | `NULL` | |
| `raw_response_sanitized` | `JSONB` | `NULL` | PII-redacted response metadata |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

### 3.10 `suppression_list`
| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PK` | |
| `business_id` | `UUID` | `FK -> businesses.id` | |
| `phone_e164` | `VARCHAR(20)` | `NOT NULL` | Unique per `business_id` |
| `reason` | `VARCHAR(120)` | `NOT NULL` | `customer_opt_out`, `invalid_number`, `manual_block` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT NOW()` | |

---

## 4. Local Android Storage & Client Serialization Policy
- Flutter will store non-sensitive UI preferences locally (`shared_preferences`), and store auth tokens in encrypted Android Keystore-backed storage (`flutter_secure_storage`).
- Temporary offline draft caching (if added later) must use encrypted or app-private storage and never store provider API keys.
- Client financial values (`Money`) serialize `amount` strictly as exact decimal strings (never `double`) paired with a separate uppercase ISO 4217 `currency` code (`YER` default), matching PostgreSQL `NUMERIC(18, 2)`.
- Client phone records preserve both `originalInput` (audit string) and `normalizedNumber` (E.164 `+967...` string) alongside resolved `regionCode`.

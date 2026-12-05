# System Architecture — Debt Reminder

## 1. Architectural Overview
Debt Reminder uses a **Client–Backend Decoupled Architecture**:
1. **Android Client (Flutter / Dart)**: Responsible for presentation, Arabic RTL UX, local Excel/CSV parsing & pre-upload preview, campaign configuration, monitoring, and report viewing/export.
2. **Backend Platform (Evaluated Recommendation: Python + FastAPI + PostgreSQL + Redis + Worker)**: Responsible for persistent storage, authentication, suppression enforcement, persistent message queues, rate limiting, retries, webhook ingestion, and third-party provider credentials.

> **Why Messaging Must Run on a Backend (Not on the Android Device)**
> - Android OS kills background processes aggressively (Doze mode, OEM battery savers), making reliable multi-hundred message campaigns from the phone unreliable.
> - Official Meta WhatsApp Cloud API requires a public HTTPS webhook endpoint to receive real delivery receipts (`sent`, `delivered`, `read`, `failed`).
> - Provider API secrets (Meta Access Token, SMS API keys) MUST NEVER be embedded inside an Android APK, where they can be extracted via reverse engineering.
> - Direct Android SIM bulk SMS is restricted by Google Play policies, carrier spam filters, and Android OS rate limits.

---

## 2. Backend Technology Stack Evaluation

| Component | Candidate | Necessity & Justification | Compatibility with Project | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| **Language** | **Python 3.12+** | Rapid backend development, strong typing (Pydantic v2), first-class decimal support (`decimal.Decimal`), mature HTTP/async ecosystem. | High — ideal for API + integration adapters + Excel/report tooling. | **Recommended** |
| **Web Framework** | **FastAPI** | Async I/O, automatic OpenAPI schema generation (helps keep Dart DTOs in sync), dependency injection, Pydantic validation. | High — clean REST + SSE/WebSocket progress endpoints for Flutter. | **Recommended** |
| **Primary Database** | **PostgreSQL 16+** | ACID transactions, `NUMERIC(18, 2)` exact financial precision, `UNIQUE` constraints for idempotency keys, JSONB for provider payloads/audit logs. | High — essential for preventing duplicate sends and preserving debt accuracy. | **Recommended** |
| **Queue & Cache** | **Redis 7+** | Low-latency task queue broker, distributed rate-limiting (token bucket per provider/tenant), campaign pause/resume state flags. | High — complements PostgreSQL without overloading DB polling. | **Recommended** |
| **Background Worker** | **ARQ / Celery / Dramatiq** | Decouples HTTP request cycle from slow external provider calls; provides exponential backoff retries and concurrency limits. | High — `ARQ` (asyncio + Redis) fits FastAPI natively; `Celery` or `Dramatiq` if complex routing grows. | **Recommended (Evaluate ARQ vs Celery in Phase 7)** |

---

## 3. Flutter Android Client Architecture
The Flutter app follows a **feature-first modular architecture** inside `lib/`:

```text
lib/
├── main.dart            # ProviderScope + DebtReminderApp entry point
├── l10n/                # ARB translation files (app_ar.arb, app_en.arb) & generated AppLocalizations
├── app/
│   ├── app.dart         # DebtReminderApp (MaterialApp.router) & appLocaleProvider (ar RTL default)
│   ├── router/          # Centralized GoRouter configuration & named routes
│   └── theme/           # Material 3 ColorScheme, AppSemanticColors, Typography, Spacing, ThemeMode provider & preview
├── core/
│   ├── config/          # Compile-time AppConfig (non-secret --dart-define values)
│   ├── constants/       # AppConstants (YE default region, +967, YER, extensions)
│   ├── errors/          # AppException hierarchy
│   ├── services/        # Cross-cutting client services (HTTP, storage - planned)
│   └── utils/           # PhoneNumberNormalizer, PhoneNumberResult, Money, MoneyParser
├── features/
│   ├── dashboard/       # Summary metrics and quick actions (data/domain/presentation)
│   ├── customers/       # Customer list, search, opt-out/suppression (data/domain/presentation)
│   ├── debts/           # Debt records and import batch tracking (data/domain/presentation)
│   ├── imports/         # Excel/CSV picking, parsing, mapping, preview (data/domain/presentation)
│   ├── messaging/       # Templates & channel message configuration (data/domain/presentation)
│   ├── campaigns/       # Campaign wizard, confirmation, live monitor (data/domain/presentation)
│   ├── history/         # Sending history & attempt audit log (data/domain/presentation)
│   ├── reports/         # Delivery analytics and report export (data/domain/presentation)
│   └── settings/        # Tenant/business settings, country code, backend config (data/domain/presentation)
└── shared/
    ├── models/          # Cross-feature domain/UI models
    └── widgets/         # Reusable Material 3 RTL UI kit (buttons, fields, cards, badges, states, confirm dialog)
```

### Key Client Patterns
- **State Management**: `flutter_riverpod: ^3.3.2` (`ProviderScope`, `ConsumerWidget`, `Provider`, `NotifierProvider`) adopted in `T1.1` for compile-safe DI, testable providers, and UI/logic separation.
- **Navigation**: `go_router: ^17.5.0` exposed via `appRouterProvider` with centralized `AppRoutes` constants.
- **Localization & RTL**: `flutter_localizations` + `intl: ^0.20.2` + `flutter gen-l10n` (`l10n.yaml`, `app_ar.arb` template, `app_en.arb`) wired to `appLocaleProvider` defaulting to `Locale('ar')` (automatic RTL `Directionality`) with `Locale('en')` (LTR) supported.
- **Phone Normalization**: `phone_numbers_parser: ^9.2.4` wrapped by `PhoneNumberNormalizer` (`normalizePhoneNumber`), defaulting to `'YE'` (`+967`), normalizing valid local/international numbers to E.164 while preserving `originalInput` and distinguishing invalid vs. ambiguous inputs.
- **Financial Precision**: `decimal: ^3.2.7` wrapped by immutable `Money` (separate `currency`, `YER` default, currency-mismatch guards, zero `double` usage even in formatting) and `MoneyParser` (Arabic-Indic digits/separators, strict grouping/ambiguous separator rejection, explicit-only rounding via `Money.round`).

---

## 4. High-Level Component & Data Flow

```text
[Flutter Android App]
   │  1. Local Excel/CSV parse & validation preview
   │  2. User confirms import (HTTPS + Auth)
   ▼
[FastAPI Backend] ──► [PostgreSQL] (Customers, Debts, Templates, Campaigns, Messages)
   │
   │  3. User confirms campaign -> enqueue eligible items
   ▼
[Redis Queue] ──► [Background Worker]
                     ├──► Rate Limiter & Suppression Check
                     ├──► Idempotency Guard
                     ├──► [WhatsApp Cloud API Adapter] ──► Meta Graph API
                     └──► [SMS Provider Adapter]        ──► Yemen-capable SMS Gateway
                                                               │
[Webhooks / Polling] ◄─────────────────────────────────────────┘
   │  4. Update message status: ACCEPTED -> DELIVERED / READ / FAILED
   ▼
[PostgreSQL] ──► [Flutter App] (Live campaign progress & exportable reports)
```

---

## 5. External Integrations

### 5.1 WhatsApp Integration (Official Meta Cloud API)
- Uses Meta Graph API (`POST /{phone-number-id}/messages`) with pre-approved `template` messages for outbound business-initiated debt reminders.
- Webhook endpoint (`GET` verification challenge + `POST` signed event handler using `X-Hub-Signature-256`) updates delivery lifecycle (`sent`, `delivered`, `read`, `failed`).
- Unofficial WhatsApp Web automation, scraping, or accessibility-service UI clicking is **strictly prohibited**.

### 5.2 SMS Integration (Provider-Agnostic Adapter)
- Designed behind an abstract `SmsProviderPort` interface (`send_sms`, `get_delivery_status`, `parse_webhook`).
- Must support UTF-16 / UCS-2 Arabic encoding and multi-part SMS length calculation.
- **Yemen Availability Gate**: Before implementing a concrete adapter in Phase 10, candidate SMS gateways (local Yemeni aggregators and international aggregators with verified Yemen carrier termination for Yemen Mobile, Sabafon, YOU, Y) must be evaluated for delivery reliability, sender ID registration, pricing, and API support.

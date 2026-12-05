# Deployment Guide — Debt Reminder

> **Status**: Baseline Draft (Full release & server runbook to be completed in Phases 7 and 12).

## 1. Environments
| Environment | Purpose | Backend Transport | Secrets Storage |
| :--- | :--- | :--- | :--- |
| **Local Dev** | Feature development & unit/widget tests | Localhost / emulator loopback | Local `.env` (gitignored) |
| **Staging** | End-to-end Android + Backend + Webhook testing | HTTPS (TLS) | Server environment / secret manager |
| **Production** | Live business campaigns | HTTPS (TLS 1.2+) | Managed secret store / encrypted env |

---

## 2. Flutter Android App Build Prerequisites
- Flutter SDK `3.38.9` (stable) / Dart `3.10.8+`
- Android SDK & Java 17 (configured in `android/app/build.gradle.kts`)
- Release builds must later replace `com.example.debt_reminder` and debug signing config in `android/app/build.gradle.kts` (tracked in `KNOWN_ISSUES.md` / Phase 12).

### Build Commands (Future)
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
```

---

## 3. Backend Deployment Architecture (Planned Phase 7+)
- **API Service**: FastAPI behind Uvicorn/Gunicorn + reverse proxy (Nginx/Caddy/Cloud Load Balancer) terminating TLS.
- **Worker Service**: Dedicated background worker process(es) consuming Redis queue.
- **Database**: Managed PostgreSQL 16+ with automated daily encrypted backups.
- **Cache/Broker**: Managed or persistent Redis 7+ (`appendonly yes`).
- **Webhooks**: Public HTTPS URL required by Meta WhatsApp Cloud API (`/api/v1/webhooks/whatsapp`).

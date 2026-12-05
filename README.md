# Debt Reminder (تطبيق التذكير بالديون)

An Android-only Flutter application and backend messaging architecture designed for businesses to import customer debt lists from Excel/CSV files and send personalized debt reminders reliably via **WhatsApp (Official Meta Business Cloud API)** and **SMS**.

> **Current State**: **Phase 0 (Initialization & Documentation)** complete. The repository currently contains the clean Flutter scaffold (`lib/main.dart`) alongside the initialized project memory, architecture, and roadmap documentation. Application features are not yet implemented.

---

## Key Capabilities (Planned)
- **Arabic-First RTL UI**: Built with Flutter & Material Design 3 for Android.
- **Safe Excel/CSV Import**: Arabic/English column recognition, manual mapping, phone normalization preserving leading zeros & international prefixes, exact decimal precision, duplicate detection, and mandatory preview before import.
- **Automated Messaging Engine**: Backend-driven queue (FastAPI + PostgreSQL + Redis + Workers) with idempotency keys, rate limiting, retries, pause/resume, opt-out suppression, and real delivery tracking.
- **Official Channels**: Meta WhatsApp Business Cloud API and a Yemen-compatible SMS provider adapter.

> Debt Reminder is **not** an accounting system; it focuses exclusively on automated, auditable debt reminder workflows.

---

## Project Structure & Documentation
- `project_memory/` — Continuity source of truth (`PROJECT_CONTEXT.md`, `CURRENT_STATUS.md`, `NEXT_TASKS.md`, `TASK_HISTORY.md`, `KNOWN_ISSUES.md`, `TECHNICAL_DECISIONS.md`, `SESSION_LOG.md`).
- `docs/` — Engineering specifications:
  - [Product Requirements](docs/PRODUCT_REQUIREMENTS.md)
  - [System Architecture](docs/SYSTEM_ARCHITECTURE.md)
  - [Database Design](docs/DATABASE_DESIGN.md)
  - [API Documentation](docs/API_DOCUMENTATION.md)
  - [UI/UX Guidelines](docs/UI_UX_GUIDELINES.md)
  - [Security & Privacy](docs/SECURITY_PRIVACY.md)
  - [Testing Strategy](docs/TESTING_STRATEGY.md)
  - [Roadmap](docs/ROADMAP.md)
  - [Deployment Guide](docs/DEPLOYMENT_GUIDE.md)
- `prompts/` — Reusable AI continuity prompts (`MASTER_PROMPT.md`, `NEW_SESSION_PROMPT.md`, `TASK_EXECUTION_PROMPT.md`).

---

## Verified Local Environment
- **Flutter**: `3.38.9` (stable)
- **Dart**: `3.10.8`
- **Target Platform**: Android (`android/`)

## Verification Commands
```bash
flutter analyze
flutter test
```

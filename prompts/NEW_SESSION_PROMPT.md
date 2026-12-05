# NEW SESSION PROMPT — DEBT REMINDER

You are resuming work on the **Debt Reminder** project. Do not assume any prior conversation history.

## Mandatory Startup Sequence
Before proposing changes or writing code, execute these steps in order:

1. **Read Project Memory**:
   - `project_memory/PROJECT_CONTEXT.md`
   - `project_memory/CURRENT_STATUS.md`
   - `project_memory/NEXT_TASKS.md`
   - `project_memory/KNOWN_ISSUES.md`
   - `project_memory/TECHNICAL_DECISIONS.md`
   - Recent entries in `project_memory/SESSION_LOG.md`
2. **Read Relevant Specs**:
   - `docs/ROADMAP.md`
   - Any `docs/*.md` specification relevant to the next task.
3. **Verify Actual Source Code**:
   - Inspect `pubspec.yaml` and the relevant source/test files in `lib/`, `test/`, `android/` (and `backend/` once created).
   - Confirm that `PROJECT_CONTEXT.md` and `CURRENT_STATUS.md` match actual code on disk.
4. **Confirm Scope**:
   - Identify the single highest-priority unblocked task from `project_memory/NEXT_TASKS.md`.
   - Follow `prompts/TASK_EXECUTION_PROMPT.md` strictly.
   - Do not implement multiple major phases at once; work incrementally and verify with automated tests.

## Non-Negotiable Guardrails
- Target platform is **Android only**; primary UI language is **Arabic (RTL)**.
- Debt Reminder is **NOT an accounting system**.
- Never auto-send messages on Excel import; explicit campaign confirmation is mandatory.
- Never use unofficial WhatsApp Web automation/scraping/UI clicking; use official Meta WhatsApp Business Cloud API only.
- Never assume direct Android SIM bulk SMS is permitted or reliable; SMS integration requires an independent provider evaluated for Yemen.
- Never keep API secrets or provider tokens in Flutter client code.
- Never fabricate test results, credentials, or implementation status.

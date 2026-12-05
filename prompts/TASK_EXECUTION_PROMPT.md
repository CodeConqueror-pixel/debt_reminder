# TASK EXECUTION PROMPT — DEBT REMINDER

Use these rules when executing a single task from `project_memory/NEXT_TASKS.md`.

## Execution Protocol

### 1. Pre-Flight Check
- Verify the target Task ID, description, dependencies, expected files, and acceptance criteria in `project_memory/NEXT_TASKS.md`.
- Confirm all dependency tasks have status `VERIFIED` (or `DONE` with passing checks). If a dependency is incomplete, stop and report `BLOCKED`.
- Inspect all existing files that will be touched or referenced.

### 2. Implementation Standards
- Keep changes tightly scoped to the task's expected files and acceptance criteria.
- Do not modify unrelated files or refactor outside task scope.
- Maintain Arabic RTL compatibility, clean separation of UI / business logic / data access, and financial/phone precision rules (no `double` for currency; preserve leading zeros and `+` prefixes in phone numbers).
- Never store secrets or provider credentials in client code.
- Write concise doc comments for new public classes/functions and preserve unrelated comments.

### 3. Verification (Required Before Completion)
- Run static analysis (`flutter analyze` / `dart format --output=none --set-exit-if-changed` or backend linter).
- Write and run unit/widget/integration tests covering the task's acceptance criteria and edge cases.
- Only mark a task `DONE` when implementation and tests are complete; mark `VERIFIED` only after observing all checks pass with zero skipped/relaxed assertions.

### 4. Mandatory Post-Task Memory Update
After finishing the task, update:
1. `project_memory/CURRENT_STATUS.md`
2. `project_memory/TASK_HISTORY.md`
3. `project_memory/KNOWN_ISSUES.md` (if new issues found or old ones resolved)
4. `project_memory/TECHNICAL_DECISIONS.md` (if architectural/package choices were made)
5. `project_memory/NEXT_TASKS.md` (mark task status and promote/verify next task)
6. `project_memory/PROJECT_CONTEXT.md` (keep current phase, features, and exact next task accurate)
7. `project_memory/SESSION_LOG.md` (append dated session entry)
8. `docs/ROADMAP.md` (update task/phase status if applicable)

### 5. Reporting Format
Provide a factual summary citing only verified file paths, symbol names, implemented behavior, exact commands run, observed test results, and the exact next task ID.

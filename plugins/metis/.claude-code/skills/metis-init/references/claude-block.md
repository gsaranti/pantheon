## Metis workflow

This project uses Metis — a lightweight toolset for keeping a project's intent, status, and history legible across agent sessions.

**State on disk** lives in `.metis/`:
- `SYNTHESIS.md` — what we're building (the standing orientation).
- `BUILD.md` — the build backlog: items under *To build* / *Built*.
- `CURRENT.md` — session handoff and the active-task pointer. Read first on any new session.
- `INDEX.md`, `CONTRADICTIONS.md`, `QUESTIONS.md`, `RESOLVED.md` — reconciliation artifacts for the project's `docs/` corpus (created when one exists).
- `config.yaml` — project name and Metis version pin.

**Workflow primitives** (type `/metis-` for the full list):
- `/metis-session-start` — load `.metis/CURRENT.md` and orient.
- `/metis-reconcile` — read `docs/`, surface contradictions and open questions.
- `/metis-walk-open-items` — resolve those items one at a time into the docs.
- `/metis-build-spec` — finalize `.metis/SYNTHESIS.md` and produce the `.metis/BUILD.md` backlog.
- `/metis-plan-task`, `/metis-implement-task`, `/metis-review-task` — the per-task loop.
- `/metis-session-end` — update `.metis/CURRENT.md` for next session.

**Path conventions** in Metis skill instructions — resolve by prefix:
- `.metis/...` and `docs/...` — relative to the project root.
- `${CLAUDE_PLUGIN_ROOT}/...` — relative to the Metis plugin install on disk.
- Anything else (e.g., `references/foo.md`, `references/foo.sh`) — relative to the skill's own folder.

Plans live in chat by default; only `CURRENT.md` persists session-to-session continuity.

---
name: metis-session-end
description: Update .metis/CURRENT.md with the session handoff, and move any completed item to Built in .metis/BUILD.md.
disable-model-invocation: true
---

# /metis-session-end

Close out the session: rewrite `.metis/CURRENT.md`, and move any item completed this session to *Built*.

## Preconditions

`.metis/` must exist. If it does not, stop and point at `/metis-init`.

## Load

- The current `.metis/CURRENT.md`.
- `.metis/BUILD.md`, when an item was completed this session.
- The session's in-flight state from conversation context — what happened, what was decided, what is queued, and any plan, implementation return, or review verdict.

## Do not load

- Other `.metis/` artifacts (`SYNTHESIS.md`, `INDEX.md`, `CONTRADICTIONS.md`, `QUESTIONS.md`, `RESOLVED.md`). The handoff is about session state, not project state.
- `docs/`.

## Read first

`references/session-handoff.md` — read before writing the handoff.

## Write scope

- **`.metis/CURRENT.md`** — full rewrite. The handoff is the cumulative state, not an append log.
- **`.metis/BUILD.md`** — only to move a completed item from *To build* to *Built*, as a surgical `Edit`. Nothing else in the file changes.

### Do not write to

- Other `.metis/` files, `docs/`, `.claude/`.

## Invocation prompt

Trailing prompt: see `${CLAUDE_PLUGIN_ROOT}/references/command-prompts.md`.

## Return

- **Handoff summary** — the blocks of the new `CURRENT.md`, rendered inline.
- **Backlog updates** — any item moved to *Built* and the new active item; for an item still in progress, its next task. "No change" if nothing advanced.
- **Pending decisions** — any architectural choice made this session that should be remembered but wasn't captured in the docs, the code, or a commit message. Surfaced as a flag for the user.

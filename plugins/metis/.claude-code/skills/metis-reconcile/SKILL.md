---
name: metis-reconcile
description: Read the docs corpus and produce SYNTHESIS.md, INDEX.md, CONTRADICTIONS.md, and QUESTIONS.md in .metis/.
disable-model-invocation: true
---

# /metis-reconcile

Read everything under `docs/`. Produce four reconcile artifacts: `.metis/SYNTHESIS.md`, `.metis/INDEX.md`, `.metis/CONTRADICTIONS.md`, `.metis/QUESTIONS.md`.

## Preflight

Run `references/reconcile-preflight.sh` before reading. It exits non-zero if `docs/` is missing (surface the error and stop). Otherwise it reports `STATUS` (`fresh` / `rereconcile`), `SIZE_CLASS` (`small` / `medium` / `large`), and counts for the corpus and any prior items. It also pre-creates any missing artifact as a stub, so every write can be an `Edit`.

## Load

- The source docs under `docs/`.
- On `rereconcile`, the prior `.metis/CONTRADICTIONS.md` and `.metis/QUESTIONS.md`.

## Do not load

- `.metis/RESOLVED.md`.
- `.metis/BUILD.md`.

## Read first

`references/reconciling-docs.md` — read before drafting any of the output artifacts.

## Write scope

Write across the read, not in a terminal batch: `INDEX.md` grows as concepts surface, and `CONTRADICTIONS.md` / `QUESTIONS.md` accrue as items are found. Prefer an `Edit` against the existing file over a full `Write` that re-emits unchanged content — that is what keeps reruns cheap. The preflight's stubs haven't been read this session, and Claude Code rejects a write to an unread file: `Read` each artifact before its first `Write` or `Edit`.

- `.metis/SYNTHESIS.md` — written whole once the read is done; on `rereconcile`, rewritten from the current corpus rather than patched.
- `.metis/INDEX.md` — on `rereconcile`, add, update, or remove individual entries and leave unchanged entries in place.
- `.metis/CONTRADICTIONS.md`, `.metis/QUESTIONS.md` — on `rereconcile`, edit prior items in place per *Re-reconcile* in `references/reconciling-docs.md`.

Do not write to `.metis/RESOLVED.md`, any source doc under `docs/`, or `.metis/BUILD.md`.

## Invocation prompt

Trailing prompt: see `${CLAUDE_PLUGIN_ROOT}/references/command-prompts.md`.

## Return

One message to the user:

- **Files written** — the four paths, with item counts for `CONTRADICTIONS.md` / `QUESTIONS.md` (open / deferred) and, on `rereconcile`, how many prior items were re-framed or dropped.
- **Coverage** — which docs were read in full and which only in part, and any passages deliberately left for a later pass. On `SIZE_CLASS=large`, this is where an incomplete read is said plainly.
- **Next step** — `/metis-walk-open-items` when there are open items; `/metis-build-spec` when the open set is empty.

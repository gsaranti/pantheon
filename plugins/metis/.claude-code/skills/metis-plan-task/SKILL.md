---
name: metis-plan-task
description: Produce an implementation plan for one task — a BUILD.md item, the next slice of an in-progress item, or free text. Plan stays in chat.
disable-model-invocation: true
---

# /metis-plan-task

Produce one implementation plan for one task. The plan stays in chat; nothing is written to disk.

## Arguments

- **Trailing task** — optional. What to plan: a `BUILD.md` item title, a narrower slice of an item already in progress, or free text.
- **No argument** — present the `To build` items as a pick-one selector, with the active task from `CURRENT.md` (the item in flight, or next up) as the recommended first option and an escape hatch for free text. Wait for the pick before planning. If there is no backlog and nothing active, ask plainly what to plan.

## Context expected from session-start

`.metis/CURRENT.md`, `.metis/SYNTHESIS.md`, `.metis/INDEX.md`, and `.metis/BUILD.md` (when they exist), loaded by `/metis-session-start`. `SYNTHESIS.md` is what's being built; `BUILD.md` holds the item's entry; `CURRENT.md`'s *Active task* and *Current state* say which item is live and, for an item already in progress, what's done and what's next; `INDEX.md` maps the concepts an item names to source-doc paths.

If any is missing — the session began without a session-start — read them as the plan turns on them.

## Load (task-specific)

- The source-doc passages the item links or points at, resolved via `INDEX.md`. The architectural reasoning the plan must not silently work against lives there, not in `BUILD.md`.
- The code the plan turns on. Dispatch `metis-code-explorer` only when the surface is unfamiliar enough that planning would otherwise be guessing.
- `metis-domain-researcher`, when a step would commit to a technical choice the corpus does not cover.

## Do not load

- `.metis/CONTRADICTIONS.md`, `.metis/QUESTIONS.md`, `.metis/RESOLVED.md` — reconcile/walk artifacts.
- Other session state beyond the above.

## Read first

`references/planning-a-task.md` — read before drafting.

## Write scope

None. If the session ends before implementation, `/metis-session-end` captures the plan's key shape in `.metis/CURRENT.md`.

## Invocation prompt

The trailing text is the task (see *Arguments*). Direction beyond naming the task — "follow the existing retry pattern" — is handled per `${CLAUDE_PLUGIN_ROOT}/references/command-prompts.md`.

## Return

The plan, in chat, in the shape from `references/planning-a-task.md` — or, when the task appears already substantially done, the evidence finding instead of a plan.

After the plan: one line on the next step (`/metis-implement-task`), and a tip: *"For Claude Code's native plan-mode review UI, run this in plan mode (Shift+Tab) before invoking."*

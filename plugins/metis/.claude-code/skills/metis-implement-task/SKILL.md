---
name: metis-implement-task
description: Implement a planned task. Closes with verification output and a scope report.
disable-model-invocation: true
---

# /metis-implement-task

Implement the task described by the plan in context, and close with verification output and a scope report.

## Context expected

A plan or description in conversation context, from any of:

- A `/metis-plan-task` plan earlier in this session.
- An informal plan or description discussed with the user this session.
- `.metis/CURRENT.md` loaded by `/metis-session-start` — a prior session captured the plan there.
- The trailing prompt, when it's specific enough to serve as the brief.

If none is present, ask before proceeding — implementing against an unstated brief is the drift this skill exists to prevent.

When the plan has a *Task scope*, it covers one task toward a larger `BUILD.md` item. Implement that task, not the whole item.

Start from a clean tree. Uncommitted changes outside `.metis/` would land in this task's review, so ask the user to commit them before the first edit — or stash them, if they're unrelated to the item. An approved earlier task of the item must be committed: stashed, it never reaches the delivered item. Then note the start commit — `git rev-parse HEAD`, or `empty` in a repository with no commits yet; review diffs from it. A re-run after a rejected review skips both steps and keeps the original start commit: the uncommitted changes are its own earlier attempt.

## Load (task-specific)

- The code the task changes, on demand.
- Source-doc passages the plan cites or the description points at.

## Do not load

- `.metis/CONTRADICTIONS.md`, `.metis/QUESTIONS.md`, `.metis/RESOLVED.md`.
- Other session state beyond the plan and what it points at.

## Read first

`references/honest-scope-reporting.md` — read before composing the closing scope report.

## Write scope

- **Code and test files.** The planned surface is the files the plan's steps name. Edits the planned change forces mechanically — a caller, a fixture, an import — are fine; mark them under *Files changed*. A change outside the plan's shape is not (see *Knowing when to stop*).

### Do not write to

- Anything under `.metis/` — `/metis-session-end` captures implementation state if the session ends before review.
- `.claude/`.

## Invocation prompt

Trailing prompt: see `${CLAUDE_PLUGIN_ROOT}/references/command-prompts.md`.

## Knowing when to stop

Prefer surfacing a stuck verification to grinding on it. Stop and report, rather than keep fixing, when making verification pass would take the work outside the plan's shape:

- **Scope creep** — the fix changes behavior or design the plan didn't cover, rather than following mechanically from what it did.
- **Collateral risk** — the fix looks right for the failure but risks behavior the plan doesn't touch: an unrelated test, an integration the plan didn't anticipate.

When stopping, make no further fixes. Close with the verification output as-is, one line on what was tried, and a Finding naming the likely cause — description-vs-implementation gap, stale fixture, unanticipated dependency, two outcomes bundled into one task. A failure that pulls the work outside its planned shape means the plan or description was wrong; it is not something to solve by widening on the fly.

## Return

- **Start commit** — the commit implementation began from, or `empty`.
- **Files changed** — code and test paths touched, one line each; mark any outside the files the plan named.
- **Verification** — the plan's verification command (or, with no plan, one that proves the description's outcome), its exit status, and the relevant lines of its actual output — pasted, not paraphrased.
- **Scope report** — per `references/honest-scope-reporting.md`.
- **Item status** — for a `BUILD.md` item: "completes the item", or "item continues" with the remaining tasks from the plan's *Task scope*. Omit for free-text work.
- **Findings** — upstream flags: description gaps, scope conflicts, architectural questions the implementation surfaced.
- **Next step** — `/metis-review-task`.

All of this stays in chat; `/metis-session-end` captures it in `CURRENT.md` if the session ends before review.

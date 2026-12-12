---
name: metis-review-task
description: Dispatch the metis-task-reviewer subagent to judge a diff against the task's description, plan, and scope report. Returns a verdict with per-criterion evidence.
disable-model-invocation: true
---

# /metis-review-task

Dispatch the `metis-task-reviewer` subagent to review one implementation against the task it was meant to deliver.

## Context expected

From conversation context, or rehydrated from `.metis/CURRENT.md` via `/metis-session-start`:

- The **description** the work was implemented against.
- The **plan**, if one was produced — including its *Task scope* when the task covers part of an item.
- The implementer's **return** — start commit, files changed, scope report, item status.

If the description or the scope report is missing, ask the user before dispatching — reviewing an unstated brief is the mirror of implementing one.

## Preflight

Run `references/review-task-preflight.sh`, passing the implementer's start commit (a SHA, or `empty`) as its argument when known. It resolves the diff base itself and reports:

- `DIFF_BASE` — what the subagent diffs the working tree against: the start commit; the empty tree for a task begun before the repository's first commit; otherwise the merge-base with `main` / `master` (or their `origin/` forms); otherwise `HEAD`, with a warning on stderr that committed work is out of scope.
- `DIFF_PRESENT` — `yes` if, outside any `.metis/` directory, the working tree differs from `DIFF_BASE` or untracked files exist.

Settle the boundary before reading `DIFF_PRESENT`:

- **Outside a git repo** (non-zero exit) — stop and say so.
- **Start commit rejected** (non-zero exit: it doesn't resolve, or is no longer an ancestor of `HEAD`, typically after a rebase) — ask the user for the commit the task now starts from and re-run with it. Don't fall back to the branch diff.
- **Fallback warning** — ask for the start commit and re-run with it.
- **No start commit, and earlier tasks of the same item are committed on the branch** — the branch diff includes their work: ask where this task began and re-run with it.

Then, if `DIFF_PRESENT=no`, return an "empty diff" finding without dispatching.

## Subagent dispatch

One structured prompt carrying the description, the plan, the implementer's return, `DIFF_BASE`, and the trailing prompt verbatim. The subagent computes the diff itself.

## Write scope

None.

## Invocation prompt

Forwarded verbatim to the subagent (e.g., narrowing the diff range, flagging a specific concern).

## Return

Relay the subagent's review as returned (or its "empty diff" finding as-is), then the next step:

- `approve` / `approve-with-nits` — the user commits/merges; `/metis-session-end` records the task done and, when it was the item's last task, moves the item to *Built*.
- `reject-with-reasons` — back to `/metis-implement-task` with the reviewer's findings as the trailing prompt.

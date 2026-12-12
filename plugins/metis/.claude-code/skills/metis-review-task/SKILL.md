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

- `DIFF_BASE` — what the subagent diffs the working tree against: the start commit; the empty tree for a task begun before the repository's first commit; otherwise the merge-base with `main` / `master` (or their `origin/` forms); otherwise `HEAD`, with a warning that committed work is out of scope — when it warns, ask for the start commit rather than concluding there is nothing to review.
- `DIFF_PRESENT` — `yes` if the working tree differs from `DIFF_BASE` or untracked files exist.

It exits non-zero outside a git repo, or when the start commit doesn't resolve or is no longer an ancestor of `HEAD` — typically after a rebase. Surface that and ask the user for the commit the task now starts from; don't fall back to the branch diff.

If `DIFF_PRESENT=no`, return an "empty diff" finding without dispatching.

Without a start commit, the review covers everything the branch adds. If earlier tasks of the same item are committed on it, that includes their work — ask the user where this task began rather than reviewing the cumulative diff.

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

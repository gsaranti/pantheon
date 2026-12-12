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
- The implementer's **return** — scope report, files changed, item status.

If the description or the scope report is missing, ask the user before dispatching — reviewing an unstated brief is the mirror of implementing one.

## Preflight

Run `references/review-task-preflight.sh`. It exits non-zero if the working directory isn't a git repo. On success it reports:

- `BASELINE` — the first existing of `main`, `master`, `origin/main`, `origin/master`; empty if none (the subagent then reviews only uncommitted changes).
- `DIFF_PRESENT` — `yes` if there are uncommitted changes or commits ahead of `BASELINE`.

If `DIFF_PRESENT=no`, return an "empty diff" finding without dispatching.

## Subagent dispatch

One structured prompt carrying the description, the plan, the implementer's return, `BASELINE`, and the trailing prompt verbatim. The subagent computes the diff itself.

When earlier tasks of the same item are already committed on this branch, `BASELINE...HEAD` includes their work too — pass the commit this task started from so the subagent narrows the range.

## Write scope

None.

## Invocation prompt

Forwarded verbatim to the subagent (e.g., narrowing the diff range, flagging a specific concern).

## Return

Relay the subagent's review as returned (or its "empty diff" finding as-is), then the next step:

- `approve` / `approve-with-nits` — the user commits/merges; `/metis-session-end` records the task done and, when it was the item's last task, moves the item to *Built*.
- `reject-with-reasons` — back to `/metis-implement-task` with the reviewer's findings as the trailing prompt.

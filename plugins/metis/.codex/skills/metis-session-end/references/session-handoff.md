# Session handoff

`.metis/CURRENT.md` is the handoff note the next session reads first: the active task, what happened, where things stand, what's still open, and where to start. It should orient a fresh session from a small, predictable read rather than from the transcript. Each rewrite replaces the previous handoff, so carry forward whatever in it is still live.

Two failure modes pull against each other. Under-reporting leaves the next session to re-discover what it needs — "continued on signature verification" reads like a handoff but forces the reader to dig for the state of play. Over-reporting narrates the whole session — every file touched, every decision explored — and buries the one or two lines the next session actually needs.

## Artifact shape

Five blocks:

- **Active task.** One line naming the `BUILD.md` item in flight — or the next one up if none is started — by its title, not a copy of its body. "—" when the backlog is empty or unbuilt. This is the pointer `$metis-session-start` resumes from.
- **What happened.** Past tense, roughly 100–250 tokens. Load-bearing changes only — the shape that shifted, the surface that landed, the call that got made. A disproven approach the next session would otherwise retry counts; a routine change already in the git log does not. If every file touched makes it into this block, the block is doing the wrong job.
- **Current state.** What's in flight, blocked, or queued, tight enough to pick up from. For an item spanning several tasks, this is also its progress ledger — tasks done, every task still remaining, and which is next — so a later session resumes the item, not just the last task. See *Capturing plans and scope reports*.
- **Open questions.** One line per question, with enough context to engage without opening another file. Drop questions resolved this session. This is the session-level list — distinct from `.metis/QUESTIONS.md`, which holds docs-corpus gaps owned by reconcile.
- **Where to start.** Roughly 30–100 tokens of directive prose naming the first action for the next session. The most load-bearing block — a reader with time for only one section should be able to pick up work from it.

An empty block is fine when there is nothing to report.

## Capturing plans and scope reports

Plans and implementation returns live in chat; when a session ends mid-flow, *Current state* carries enough of them to resume. A short plan fits inline. A long one is captured by its key shape — the task scope, the verification command, the two or three load-bearing steps, the open assumptions — not transcribed.

Whenever a task sits between implementation and approval — review pending after a clean close or a mid-flow stop, or re-implementation pending after a rejected review — *Current state* carries the implementation return in compact form: the start commit (with any pre-existing paths), files changed, the scope report (an empty one says so), item status, and the task scope; after a rejection, also the reviewer's reasons. The next session's review or re-implementation needs all of it, and a re-implementation keeps the original start commit. *Where to start* points at the pending step.

## Maintaining the backlog

An item moves from *To build* to *Built* only when it is complete: every task it needed review-approved. The ledger in *Current state*, the plan's *Task scope*, and the implementer's *Item status* say what remains. Move it with a surgical `Edit` and point *Active task* at the next item up.

When a task finished but its item didn't, the item stays under *To build* and stays the active task, and *Current state* records the tasks done, every task still remaining — not just the next one — and which is next.

A task that hasn't passed `$metis-review-task` isn't done. If it's ambiguous whether an item is finished, leave it under *To build* and say what's outstanding. Most sessions move zero or one item.

## Sizing as feedback

Keep `.metis/CURRENT.md` under ~1k tokens — every new session reads it, so a bloated handoff taxes each one. A draft that runs long usually carries session history in *What happened* that the next session doesn't need, or plan detail in *Current state* that should be summarized rather than transcribed.

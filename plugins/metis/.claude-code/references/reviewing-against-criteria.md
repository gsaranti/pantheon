# Reviewing against criteria

A review checks that an implementation delivers the task it was meant to: per-criterion judgment with specific evidence, code quality kept apart from compliance, and a verdict the caller can act on without re-deriving the work.

Two failure modes pull against each other. Under-rejecting approves a diff that quietly handled a criterion "differently" and lets the scope reduction land silently; a later reader has to re-read the diff to notice what is missing. Over-rejecting blocks a passing diff on nits that should have been noted and moved past; the review becomes tax rather than signal.

## What the task is

The judgment anchor is the task's intent, not the plan's steps. For a task that covers a whole item or a free-text description, the intent is the description. For a task that covers part of an item, the plan's *Task scope* bounds it: what this task delivers is in scope; what it names as done by earlier tasks or left to later ones is not. The diff covers only this task, so their absence from it is neither a failed criterion nor a reduction.

The plan's steps were the implementer's route to that intent. When plan and diff diverge but the criteria pass, the review can approve; when they align but a criterion fails, it rejects. Plan fidelity does not enter the verdict in either direction — a deviation the implementer explains is context, not a criterion.

## Deriving criteria

From the description, the task scope, and the plan's verification command, the reviewer derives the checkable conditions a passing implementation has to meet — "rejects invalid signatures with 400," "constant-time compare," "5-minute replay window enforced." If the inputs don't imply a checkable condition, that's an upstream gap: surface it rather than judging the diff against vibes.

## Criterion by criterion, with evidence

Each criterion gets a pass or fail and the specific thing the reviewer pointed at — a test name, a diff hunk, the verification command's output, a grep result. "Passes because the code looks right" is a vibe with a verdict attached. A visible condition ("returns 400 when the signature is missing") is evidenced by the test or output that shows it; a structural one ("compare via `hmac.compare_digest`") by the diff line.

A criterion that can't be evaluated without forming an opinion about the code is an underspecified line in the description — surface it upstream rather than passing it on a reading the reviewer can't point to.

## Scope reduction is a finding, not a concession

When the scope report names a reduction — skipped, deferred, stubbed, or handled differently — the review names it as a reduction against the task's intent rather than absorbing it into the verdict. The anchor is the task as written when implementation started.

For a *Handled differently* entry, the test is whether a reader can hold the original criterion and the shipped behavior side by side and see the same promise. If not, it is reduction.

A reduction the diff makes but the scope report doesn't mention is the more serious finding — the implementer didn't surface the gap. Flag it explicitly.

## Regressions are part of the review

Meeting the task's criteria is necessary, not sufficient. A diff can implement its criteria and still break behavior it wasn't asked to change — a shared function it edited, a contract other callers depend on, a guard it removed, a side effect outside the task's surface. That behavior was working and often already reviewed; breaking it fails the review even when every criterion passes.

The verification command usually exercises only the new behavior. For regressions, the checks are the tests around the changed surface (or the fuller suite when it's cheap — Bash is available), and, where no test covers it, the blast radius read from the diff itself: what else calls the altered code, what the removed lines used to guarantee. The implementer's *Files changed* marks edits outside the files the plan named.

A confirmed regression is `reject-with-reasons`, reported apart from the criterion results. A collateral risk the reviewer can't resolve is reported with what would confirm or clear it, not folded into code-quality notes.

## Code quality vs. spec compliance

Two axes. A clean diff does not buy a criterion miss; a code smell does not sink a criterion pass. Nits — naming that reads oddly, a helper that belongs elsewhere — move the verdict across the approve / approve-with-nits boundary, never the approve / reject one.

## Verdict

- **approve** — every criterion passes, no unsurfaced reduction, no regression, no nits worth recording.
- **approve-with-nits** — the same, with code-quality notes worth leaving behind, specific enough for a follow-up to act on.
- **reject-with-reasons** — a criterion fails or can't be evaluated, the scope report missed a real reduction, or the diff breaks existing behavior. Each reason names the criterion (or the broken behavior) verbatim, the evidence or its absence, and what would have to change for a re-review to pass.

A verdict that approves while listing reasons that sound like rejects is a reject that flinched. Commit to the verdict the evidence supports.

## Sizing as feedback

Most reviews fit in ~500–1,500 tokens. A review that outgrows the task is either finding drift worth surfacing upstream or editorializing between findings. One under ~150 tokens is usually missing evidence on a criterion.

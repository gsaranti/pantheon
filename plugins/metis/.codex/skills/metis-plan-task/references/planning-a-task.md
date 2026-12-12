# Planning a task

A plan is the bridge from a task to the implementer: one task — a whole `BUILD.md` item, the next slice of an item already in progress, or a free-text description — rendered into a short, sequenced plan an implementer can execute without re-deriving the work. The plan does not contain code; it names the changes and the order they go in.

Two failure modes pull against each other. Over-planning prescribes every keystroke and pretends the description didn't already say what to do; the implementer reads a redundant summary before doing the work anyway. Under-planning hands over an outline — "add the handler, wire the verifier, test it" — and calls sequencing left to the reader a plan; the implementer ends up decomposing mid-implementation.

## Artifact shape

The plan, in chat as structured markdown:

- **Task scope** — on every plan for an item that spans more than one task, first to last: the tasks already done, what this task delivers, and the tasks still remaining (none, on the last). This is the boundary the implementer works to and the reviewer judges against.
- **Ordered steps** — the numbered sequence the implementer walks. Each step names the change in prose, the files or modules it touches, and its test approach.
- **Verification command** — one command (or a minimum set) that shows the work is done.
- **Assumptions and flags** — what the plan had to guess (named), and what it could not settle.

Files and test approach live inside each step rather than as separate sections — a cross-step touch list is just the steps' cumulative content. List only files a step can name confidently; a speculative touch list is noise. The files the steps name are the planned surface the implementer works within. Sections beyond these belong in conversation around the plan.

## One item, one or more tasks

The first plan on an item is where its task breakdown is decided. Most items fit one plan → implement → review loop: plan the whole item. When an item genuinely needs several, plan only the first coherent, independently reviewable slice and fill *Task scope* — that naming is how the implementer, the reviewer, and `$metis-session-end` know the item isn't finished when this task is.

The split is a judgment, not a quota — don't manufacture several tasks for an item one loop can finish, and don't force a genuinely multi-loop item through as one. On a later call for an item already in progress, the split is already made: plan the next task against what `CURRENT.md` says remains, and carry the split forward in *Task scope*.

## Ordered steps, not a checklist

Sequencing is the point. A set of bullets that could be executed in any order is a decomposition, not a plan. Number the steps and make the dependency between them explicit when the order alone does not show it. A step is something the implementer can execute and verify without reading the next one first.

## Test approach without forced TDD

Metis does not force TDD. Name the test approach that fits each step, chosen per step rather than per plan. A step that changes no behavior worth testing — a rename, a config change, a dependency bump — says so rather than manufacturing a test to preserve ritual.

## The verification command

Name a specific command that shows the implementation works end-to-end — `pytest tests/billing/test_webhook.py::test_signature_failure`, not "run the tests" — through the repo's native entry point (`make test`, `npm test -- <target>`) rather than an invented recipe. The implementer runs it, the reviewer reads its output, and neither has to rediscover what "the tests" meant.

If no single command can prove the work, name the minimum set and what each covers. A plan that cannot name a verification command has not committed to what "done" looks like.

## Assumptions, flags, and pushing back

An **assumption** is a guess the plan needed and can name, so the implementer and reviewer can check whether it held: *"Assumes the existing `WebhookError` type carries the right fields — fall back to a dedicated type if not."*

A **flag** is a gap the plan could not settle without an uncheckable guess. Local flags — a field type, a specific error code — go in the flags section for the implementer to defer upward.

Structural gaps don't go in the plan; they go back to the user before drafting. That covers a description that turns on behavior the source docs don't pin down, one that bundles two unrelated outcomes, one where two honest plans could be written depending on a scope detail it didn't fix, and code exploration showing the description's framing is wrong — a side effect it missed, an existing handler already doing part of the work. A plan that silently resolves a description ambiguity, widening its steps until the gap is hidden, is where drift starts.

## The task may already be done

If the code already visibly meets the description, return a finding instead of a plan: which files already exist and which parts of the description are met. The user decides what to do next. The bar is *evidence the work is substantially done*, not *every implication verified*. When the evidence is partial, produce the plan and flag the overlap in its assumptions.

## Sizing as feedback

Short by default — ~500–1,500 tokens for a normal task plan. A plan that has outgrown its description is usually two tasks wearing one plan (split it via *Task scope*), or narration between steps (trim the prose, keep the steps). A plan under ~150 tokens is almost always missing the verification command or the flags.

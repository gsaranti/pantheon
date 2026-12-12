# Writing the build spec

`/metis-build-spec` produces the pair of files the whole build runs against: `SYNTHESIS.md` — what is being built — and `BUILD.md` — the ordered backlog of items that build it. They are symbiotic: `SYNTHESIS.md` is the standing orientation any session reads to understand the project; `BUILD.md` is the work, tracked from *To build* to *Built*.

An *item* is a backlog entry; a *task* is one plan → implement → review loop. The two often coincide — one task finishes one item — but a larger item can take several tasks across loops and sessions to complete. The backlog names items; `CURRENT.md` tracks the tasks that carry an in-progress item to done.

Two failure modes pull against each other. A backlog of vague items — "build auth," "add billing" — is a table of contents, not a plan of work; the implementer re-derives the real work every time. A backlog that over-specifies — full designs, code sketches, every edge case enumerated up front — freezes decisions that belong to each item's own plan-and-implement loops, and goes stale the moment the first item reshapes the ground.

## Finalizing SYNTHESIS.md

`SYNTHESIS.md` answers *what are we building*. On a docs-first project, reconcile has already left an interim `SYNTHESIS.md`; rewrite it into its standing final form — the orientation that outlives reconcile and anchors every later session. On a prompt-seeded or existing-codebase project there is no prior synthesis; write it from the trailing prompt and what code exploration surfaces.

Keep it an orientation, not an architecture textbook: what the system is, who it serves, the shape it takes — roughly 500–1,500 tokens. The reasoning behind any single item lives in the docs that item links to, not here. `SYNTHESIS.md`'s job is to place a reader so they can tell where each backlog item fits.

## The backlog

`BUILD.md` is two lists and nothing else:

```markdown
# BUILD.md

The build backlog. Items move from To build to Built as they complete;
`.metis/CURRENT.md` names the one in flight and tracks its progress.

## To build

### <Item title>
<2–3 sentences: what this item delivers and what "done" looks like.>
Docs: `docs/foo.md §Section`, `docs/bar.md`

### <Item title>
…

## Built

*(nothing yet)*
```

After build-spec, every item sits under *To build* and *Built* is empty. Each item carries a title, a 2–3 sentence description, and links (via `INDEX.md`) to the docs that support building it. The description says what the item delivers and how you'd know it's done — enough for a later `/metis-plan-task` to plan against, not the plan itself.

The backlog and its order come from the corpus — or the trailing prompt, or for a delta the code — not from invention. Where an item has to assume something the corpus doesn't settle, name the assumption in its description so a reader can audit the bet rather than inherit it silently.

## Ordering is the work

The list is ordered, and the order is the architectural judgment this skill contributes. Sequence so each item builds on what precedes it, and so the load-bearing dependencies and the riskiest bets come early rather than surfacing late.

The first item is the first vertical slice: the thinnest end-to-end pass through the system that actually runs — one route, one write, one passing check — and, where it can, the one that exercises the riskiest architectural decision. The first thing built is then also the first test of the bet the rest of the backlog leans on. A backlog whose first item is a horizontal layer ("set up the data models") defers that proof; a vertical first slice front-loads it.

## Item granularity

Aim for one item = one task: an item small enough that a single `/metis-plan-task` → implement → review pass completes it, and large enough to be worth that pass. The 1:1 is the goal, not a rule — when a capability honestly doesn't fit one clean loop, leave it as one item and let several tasks carry it across loops and sessions (`CURRENT.md` tracks the item's progress). Don't shatter the backlog into micro-items to force the 1:1, and don't cram a multi-loop capability into an item that pretends to be a single task.

On a large project, a coarse backlog refined as items approach beats enumerating months of work up front at a precision the first slice will invalidate.

## Existing code and research

When the backlog is a delta on an existing codebase, dispatch `metis-code-explorer` once per architectural seam an item turns on, so the item's description and doc links point at the real surface it changes — e.g. *"extends the dedup layer at `src/billing/idempotency.py:42-71` to key on event-id."*

When an item would commit to a technical choice the corpus does not settle — a library, an algorithm, a system pattern — dispatch `metis-domain-researcher`. The recommendation flows into that item's description; there is no separate note.

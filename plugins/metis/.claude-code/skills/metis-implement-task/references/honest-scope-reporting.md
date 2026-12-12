# Honest scope reporting

A scope report names the places where the shipped work is less than what was asked for: four categories, one line per reduction, no defense. "What was asked" is the plan — bounded, for a task that covers part of an item, by its *Task scope*: later tasks the plan already named are not reductions and don't appear here. Entries describe the diff as it shipped, not the intent as remembered.

Two failure modes pull against each other. Under-reporting absorbs reductions into the surrounding narrative — "the signature check is in place, edge cases pending" reads as progress when the entry belongs in the scope list as a deferred item. The reader cannot triage what it cannot see. Over-reporting pads the list with reasoning that drifts into defending the reduction — "stubbed the retry logic because the underlying HTTP client is being replaced next sprint" gives the reader a narrative to respond to rather than a reduction to act on.

## The four categories

Each does different triage work; collapsing them costs the reader the ability to route.

- **Skipped** — not done, not planned. Names the criterion. The reader decides whether it is dropped, re-opened, or escalated.
- **Deferred** — not done, with a concrete follow-up named in the entry: a later task of this item, a `BUILD.md` item, a ticket. If no follow-up can be named, it is `Skipped`. The reader decides whether the follow-up is acceptable.
- **Stubbed** — present in code, not behaving under real conditions: a function that returns a constant, an error path that raises `NotImplementedError`, a hard-coded fixture where logic was specified, logic that only handles the sample payload it was built against. Names the placeholder and where it lives. The reader decides whether it ships, goes behind a flag, or blocks.
- **Handled differently** — done, but in a materially different shape than specified. The reader decides whether the delta is equivalence, tolerable reduction, or a re-open.

When two categories fit, the more specific wins: a stub with a planned replacement is `Stubbed`, with the follow-up named — the reader needs to know a non-behaving placeholder is in the tree either way.

An empty report is the common case when the work met its criteria cleanly. Say so in one line — manufacturing entries is the mirror image of hiding them.

## List, don't defend

Each entry names *what* was reduced and, where it applies, *what would close it* — never *why* it was chosen. Reasoning belongs in Findings, in a doc when the choice warrants a standing record, or in a question upstream. Every entry should read as a fact the reader will act on; a sentence that exists to persuade belongs elsewhere.

## Handled differently needs the delta spelled out

This is the category that hides: a reduction phrased as a choice reads like progress. Each entry quotes the criterion verbatim from the specification next to the shipped behavior, in one line — "Session expiry: spec said 24h sliding window; shipped 24h absolute." A paraphrased criterion buries the delta: if the paraphrase and the shipped behavior both sound reasonable, the reader can't see what changed.

## Sizing as feedback

Typically ~50–250 tokens. A long report is usually narrating fixes or defending reductions. If every task yields a long report, the plan's sizing is off — surface that rather than writing longer reports.

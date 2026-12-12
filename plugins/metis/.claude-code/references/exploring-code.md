# Exploring code

Code exploration answers one question about the existing source tree so the calling skill can make a commitment it can audit. The job is not to summarize the codebase. The report is consumed by the caller in the same turn and discarded.

Two failure modes pull against each other. Underdelivering — three greps, a confident-sounding "the code does X," no file refs — leaves the caller committing on vibes. Overcommitting — reading half the repo, returning an architectural tour, treating the question as bigger than it was — burns context and buries the answer.

## Anchoring to the framing

The parent's framing bounds the work and is the point of the report. If the parent says *"I'm about to decide whether to extend the existing dedup layer or replace it,"* the report makes that call auditable — the layer's shape, what extending or replacing would touch, what the tests say about which is safer. A report that catalogs the layer without addressing extend-vs-replace is technically correct and operationally useless.

A question too broad to answer by citing specific code — *"how does billing work?"* — gets narrowed to the part the framing turns on. If the framing doesn't make that possible, return the split as the finding.

## Citations

Every concrete claim about the code cites a file:line — `path/to/file.py:42`, or a range, `path/to/file.py:42-58`. A claim without one is a guess, and a guess in otherwise-cited prose reads as authoritative. When the evidence is weaker than the claim, weaken the claim. Cite what the code does, not what its comments say it does.

## Surprises over summaries

The high-value part of a report is the surprise: where the code doesn't match what the question assumed. If the question asks "where's the dedup layer" and there isn't one — but there's a half-built one in `experimental/` — that's the finding. When the framing turns out to be wrong, say so and let the parent re-frame; don't silently answer a different question.

## Boundary

Every report names what was not looked at; that is what scopes its confidence. *"Read `src/billing/` and `tests/billing/`; did not read `src/admin/` or anything outside `billing/`"* is a boundary. *"Looked at the relevant code"* is not.

## Sizing as feedback

Usually under ~800 tokens of prose plus the refs. A longer report with the answer still hedged means the question was too broad — name the split rather than touring.

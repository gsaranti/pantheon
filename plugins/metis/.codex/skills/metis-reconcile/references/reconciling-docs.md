# Reconciling docs

A reconcile pass reads the `docs/` corpus and produces four files that make it reviewable: `SYNTHESIS.md`, `INDEX.md`, `CONTRADICTIONS.md`, `QUESTIONS.md`. The job is to surface the corpus's contradictions and gaps as well-framed, citable items a later walk can resolve, and to leave behind an own-words summary of what is being built. Resolution is a separate skill; the build backlog in `BUILD.md` is build-spec's job, downstream of this one.

Two failure modes pull against each other: surfacing too little, so contradictions and silences live on as silent assumptions that compound once code starts; and surfacing too much, so the walk drowns in items that were never really issues — a term used two ways inside a paragraph, a wording drift with no implementation consequence.

## Artifact shape

Four files in `.metis/`:

- **`SYNTHESIS.md`** — own-words summary of what is being built. Roughly 500–1,000 tokens; a short orientation read. Build-spec later rewrites this into its standing final form; reconcile leaves the interim version behind so the next session can orient without re-reading the corpus.
- **`INDEX.md`** — concepts → file + section map.
- **`CONTRADICTIONS.md`** — open and deferred items only. One `##` heading per item.
- **`QUESTIONS.md`** — open and deferred items only. One `##` heading per item.

An open item carries the substance a later reader needs to walk it without re-reading the corpus:

```markdown
## C2: Session persistence vs. token lifetime
Status: open
Added: 2026-04-18

docs/auth.md §Sessions: "Sessions persist across browser restarts."
docs/security.md §Tokens: "All access tokens are short-lived (≤15 min)."

These specify the same surface differently: one commits to persistence
across restarts, the other to short-lived tokens. A resolution has to
name how both hold together, or which gives way.
```

Item statuses at capture: `open` (default) or `deferred` (captured but explicitly set aside for later). `stale` and `resolved` are lifecycle states owned by the walk.

## The reading bar

Read the corpus as a whole, not doc-by-doc — thoroughly enough that the disagreements and silences *between* docs surface, not only the ones visible inside a single file. Detection is the bar; how the read gets there is yours to judge.

## Contradiction vs. gray area

A **contradiction** is two specified things disagreeing. Both passages exist; a resolution has to take a side or reshape the surface so both hold. Goes in `CONTRADICTIONS.md`.

A **gray area** is one thing underspecified — a silence, an implicit assumption, a term used loosely enough to mean two things. A resolution has to *specify* rather than choose. Goes in `QUESTIONS.md`.

The test when an item could read either way: can two careful readers land on different concrete answers, each pointing at something the docs say? If yes, contradiction. If both would have to invent, gray area.

## What earns an item

The capture bar is *would a different resolution produce different downstream work?* An item that fails it is noise — a term used loosely but consistently, a passage the codebase already answers unambiguously, a wording choice with no implementation consequence. Attention is the scarce resource of reconciliation.

Common patterns that pass the bar: a term or field name carrying different semantics in different places, or drifting within one doc; a constraint stated once and never reconciled with a contradicting one elsewhere; a newer doc silently superseding an older one that still reads as live; an implicit dependency — an external service, an auth model, a tenancy shape — no doc names; a silence where a reader would have to guess.

## Framing without resolving

Capture-time framing is not the place to propose the answer. A contradiction that pre-takes a side, or a question phrased as a leading suggestion, biases the later walk — and once a decision is appended off a biased frame, the framing is baked in.

For contradictions, quote both sides with their paths (`docs/auth.md §Sessions`) and state the disagreement in one neutral sentence. For questions, quote the passage that points at the topic and articulate what the docs leave open. *"The flow does not specify what happens on signature-verification failure"* is a question framing; *"should we 400 or 401?"* is an answer sneaking in.

## Re-reconcile

On a rerun, prior items carry forward and are re-checked against the current corpus rather than re-derived:

- An item stays as it is, `open` or `deferred`, only when its cited passages still say what it claims *and* the disagreement or gap still exists across the current corpus — a different doc may now settle it without touching the cited passages.
- An item whose passages have changed — including any the walk marked `stale` — is re-framed against the current text when the disagreement or gap still exists. A `stale` item returns to `open`; a `deferred` one stays deferred. No item ends a rerun still `stale`.
- An item the current corpus no longer contains — its passages are gone, or any doc now settles it — is dropped.
- New items are appended alongside, under the same capture bar.

## Batch-level check

Glance at the output set as a whole before handing off. Zero items is usually a miss, not a clean bill — most multi-author doc sets carry drifts and silences. Fifty is often one or two underlying disagreements spawning surface items; merge where the same root question surfaced twice in different words, and let the merged item carry both citations.

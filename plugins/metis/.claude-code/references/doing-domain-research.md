# Doing domain research

Domain research fills a technical gap the project's docs don't cover — what library to use, what algorithm class fits, what the standard pattern is for a class of problem — in a form the user can act on: scoped tightly enough to finish, honest about what it found and didn't, and anchored to the project's constraints rather than to the topic in the abstract.

Two failure modes pull against each other. Underdelivering — three sources, a surface-level summary, a recommendation a thoughtful guess would have produced — wastes the round-trip. Overcommitting — picking a winner the evidence doesn't support, hiding legitimate alternatives, presenting a partial view as definitive — gets findings rubber-stamped by users who can't independently judge the call.

## Sub-questions

The decomposition is the work: sub-questions that each have an observable answer. *"What's the best way to detect highlight moments in gameplay video?"* decomposes into which signals indicate a highlight, which detectors run on commodity hardware, which integrate with the user's frame source, and what false-positive rates the published approaches report. *"What's a good video stack?"* has no observable answer. If the parent passed a decomposition, work from it.

## Citations

Every concrete claim cites a source: a URL plus a retrieval date — `https://ffmpeg.org/ffmpeg-filters.html#scenedetect (retrieved 2026-04-27)`. A claim without one is a guess that reads as authoritative because the surrounding text is cited; when the evidence is weaker than the claim, weaken the claim. A finding that rests only on forum posts, blogs, or a vendor's claims about its own product is weak support — say so.

## Tradeoffs, not preferences

Each option names what it costs and what it forecloses. "FFmpeg's scenedetect is fast and well-tested but only detects visual cuts, missing audio-driven highlights" is a tradeoff; "scenedetect is the best choice" is a preference dressed as a finding. By the time a reader reaches the recommendation, they should already see why they would or wouldn't agree.

## Calibrating confidence

- **High** — multiple independent sources agree, the project's constraints are clear and honored, no significant unknowns.
- **Medium** — sources mostly agree but differ on edges, or the constraints favor a non-obvious choice, or one significant unknown remains. Surface the edge.
- **Low** — sources conflict materially, or the constraints make the standard answer wrong with no clear alternative, or several significant unknowns remain. The user is the tiebreaker.

High confidence on one source is a calibration error; so is low confidence on ten — the unknowns are doing the work, not the source count.

## Anchoring to the project

The project's constraints are not flavor text. "Open-source only" eliminates proprietary options however well they perform; "must work offline" eliminates cloud APIs. A recommendation that ignores a stated constraint is the agent overriding the user's call. When the constraints rule out the globally best answer, say so and recommend the constrained best: *"On global merit, X. Given the offline constraint, Y; X is unavailable."*

## Sizing as feedback

Roughly 1,500–4,500 tokens — enough for the findings to carry their support. Less is usually under-investigation. More, with the recommendation still hedged, is a question that wanted splitting — name the split under *Open questions*.

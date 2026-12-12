# Changelog

All notable changes to Metis are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/), versioning follows [SemVer](https://semver.org/).

## [0.6.1] — 2026-12-11

Release closing the gaps 0.6.0's item/task split left in the dev loop, and de-duplicating the skill tree. The `.metis/` artifact shapes are unchanged.

The dev loop now carries one explicit boundary for a task that covers part of an item, so the implementer, the reviewer, and session-end stop judging a slice against the whole item. Separately, SKILL.md files and their references had been restating each other, and the copies had drifted into contradictions — pointers to deleted guidance, three diverging copies of the reviewer's return shape. Each fact now lives in one file: SKILL.md and agent files hold the contract (inputs, write scope, return fields), references hold judgment about the artifact.

### Changed

- **`/metis-plan-task` plans gain a *Task scope* section** — on every plan for an item that spans more than one task, first to last: the tasks already done, what this task delivers, and the tasks still remaining. It is the boundary the implementer works to, the reviewer judges against, and session-end reads to know whether the item is done.
- **`/metis-implement-task` returns an *Item status* line** ("completes the item" / "item continues", with the remaining tasks), replacing the instruction to name an item's unfinished tasks in the scope report — which is for reductions, not planned later work.
- **`/metis-implement-task` starts each task from a clean tree and records its start commit.** Uncommitted changes outside `.metis/` — say, an approved but uncommitted earlier task — are committed before the first edit, or stashed if they're unrelated to the item (an approved earlier task must be committed, or it never reaches the delivered item); then the start commit is noted (`git rev-parse HEAD`, or `empty` before the repository's first commit) and returned. A re-run after a rejected review keeps the original start commit. `/metis-review-task` passes it to its preflight, which now resolves the diff base itself — reported as `DIFF_BASE`, replacing `BASELINE` — so the review is bounded to the task's own changes. A start commit that is no longer an ancestor of `HEAD`, typically after a rebase, is rejected rather than silently widening the review.
- **Reviews leave out Metis's own state.** A `.metis/` directory — e.g. a `CURRENT.md` that session-end rewrote — is never task work; the preflight and the reviewer both exclude every `.metis/` directory, including one below the repository root.
- **`/metis-implement-task`'s scope rule is about the plan's shape, not its file list.** Follow-on edits the planned change forces mechanically — a caller, a fixture, an import — are allowed and marked under *Files changed*; the stop signal is a fix that goes beyond the plan's shape. The "two consecutive fix attempts" quota is gone.
- **`/metis-reconcile` re-checks prior items on a rerun.** An item carries forward only when its citations still hold and its disagreement or gap still exists across the current corpus; changed or `stale` items are re-framed against the current text (stale ones back to `open`, so none is stranded between reconcile and the walk), and items the corpus now settles — from any doc — are dropped. This replaces "preserve items marked `stale`", which contradicted the walk's hand-off of stale items to the next reconcile. `SYNTHESIS.md` is written whole once the read is done.
- **Subagent dispatch guidance moved into the agents' `description`** for `metis-code-explorer` and `metis-domain-researcher`, where the calling skill sees it, instead of reference sections only the subagent read.
- **References trimmed further.** `exploring-code.md` and `doing-domain-research.md` drop their question-scoping and source-quality method sections and their duplicate return-shape lists; the sub-question quota is gone.
- **`/metis-walk-open-items` is listed** in the CLAUDE.md / AGENTS.md workflow block.

### Fixed

- **`/metis-review-task` no longer rejects a partial task for not finishing its item.** The reviewer judged against the description's intent — for task 1 of a multi-task item, the whole item — so later tasks surfaced as failed criteria or unsurfaced reductions — and on an item's last task, work earlier tasks shipped did too. It now judges against *Task scope*, and reviews from the task's start commit so a branch carrying earlier tasks isn't reviewed as one cumulative diff. Without a start commit it reviews from the branch's merge-base, and asks where the task began when earlier tasks of the item are committed on the branch.
- **The reviewer's diff includes staged changes and untracked files.** It used plain `git diff`, which misses staged work, and no diff shows untracked files — so the preflight could report changes the reviewer then couldn't see. It now diffs the working tree against `DIFF_BASE` and lists untracked files to inspect. The preflight's `DIFF_PRESENT` checks those same two inputs instead of `git status`, so the two always agree — it counts untracked files even under `status.showUntrackedFiles=no`, and doesn't dispatch for a staged edit that was undone in the working tree.
- **`/metis-session-end` keeps review inputs when a session ends after a clean implementation.** Only a stopped implementation's scope report was carried into `CURRENT.md`, so a next-session review found no scope report and had to ask. Whenever a task sits between implementation and approval — review pending, or re-implementation pending after a rejected review — *Current state* now carries the compact implementation return (start commit, files changed, scope report explicitly empty if nothing was reduced, item status, task scope) plus any rejection reasons, so a re-implementation keeps the original start commit.
- **The review preflight warns instead of silently shrinking the review.** With no start commit and no `main`/`master` sharing history with `HEAD` (an orphan or grafted branch), it falls back to uncommitted changes only and now says so on stderr, and review-task asks for the start commit before treating the result as an empty diff. It also tries each candidate branch rather than stopping at the first one that exists.
- **The reviewer's return shape is defined once** (in the agent file), and now has its *Regressions* section; the reference's copy had no slot for the regressions it required.
- **`/metis-reconcile` no longer points at guidance that doesn't exist** — the "slicing guidance" and "completeness caveat" removed with 0.6.0's reading-procedure trim. Coverage now states plainly what was and wasn't read in full.
- **`/metis-walk-open-items` routes a stale-only set to `/metis-reconcile`.** With nothing open and only stale items left, it suggested build-spec, whose preflight counts stale items as pending and sent the user back to the walk.
- **`/metis-plan-task` and `/metis-implement-task` agreed on a plan section that didn't exist** ("expected file changes"); the planned surface is now defined as the files the plan's steps name.
- **"Task" vs. "item" vocabulary** corrected in `session-handoff.md`, `writing-build-spec.md`, `/metis-review-task`, and the CLAUDE.md / AGENTS.md block, where `BUILD.md` entries were still called tasks.
- **Codex: no more Claude syntax from scripts or plan-task.** `$metis-init`'s summary and the `CURRENT.md` stub it writes now use `$metis-…` instead of `/metis-…`. That text moved out of `init.sh` into markdown assets (`current-stub.md`, `next-steps.md`) the generator rewrites like any other markdown; every non-markdown file — scripts of any extension, templates — is copied untouched, and the generator rejects any such file, anywhere in a skill folder, that names a command in either form (`/metis-…` or `$metis-…`, matched without word-boundary checks), since inside shell code `$metis-…` becomes a variable reference. The preflights' messages no longer name commands. The Claude Code plan-mode (Shift+Tab) tip no longer appears in the Codex plan-task skill, nor reconcile's Claude Code read-before-write instruction in the Codex reconcile skill.
- **`metis-domain-researcher`** no longer documents two different return shapes, is no longer told to surface sub-questions mid-run (a subagent returns once), and drops a trailing-prompt section for a prompt it never receives.

[0.6.1]: https://github.com/gsaranti/pantheon/releases/tag/metis@0.6.1

## [0.6.0] — 2026-08-22

`BUILD.md` becomes a living backlog of build items, and `SYNTHESIS.md` becomes the standing "what we're building" doc that `build-spec` finalizes. Together they replace the old one-shot architecture brief: `SYNTHESIS.md` says *what* the project is, `BUILD.md` tracks the *work* as items moving from **To build** to **Built**. The dev loop advances against the backlog instead of a single named vertical slice, and `CURRENT.md` carries an active-task pointer plus the in-progress item's task-level progress — so an item can take several plan → implement → review tasks, across loops and sessions, to finish.

This changes the on-disk shape of `.metis/BUILD.md` and `.metis/SYNTHESIS.md`. Existing 0.5.x projects keep working, but a `BUILD.md` written by an older `build-spec` is an architecture brief, not a backlog — delete `.metis/BUILD.md` and re-run `/metis-build-spec` to regenerate the pair in the new shape.

Alongside the structural change, the skill references were trimmed of prescriptive "how to read / how to think" guidance. Metis describes the project's development process and its artifacts; it does not teach a capable model methodology. Genuine guardrails (surface-upstream-when-stuck, default-to-ask, no-forced-TDD) are kept; reading procedures, cognitive "forcing function" tricks, and step-sizing arithmetic are gone.

### Changed

- **`BUILD.md` is now the build backlog — two ordered lists, `To build` and `Built`.** Each item carries a title, a 2–3 sentence description, and links to the docs that support building it. Ordering is load-bearing: the first item is the first vertical slice, and dependencies and risky bets come early. The old single "first vertical slice" section and the architecture prose (risk lead, data model, module boundaries) are gone — architectural reasoning now lives in the docs an item links to, navigated via `INDEX.md`.
- **Items and tasks are distinct.** A `BUILD.md` entry is an *item*; a *task* is one plan → implement → review loop. The goal is one item = one task, but a larger item can take several tasks to finish — `build-spec` sizes for the 1:1 without forcing it, and `CURRENT.md` tracks the tasks that carry an in-progress item to done.
- **`/metis-build-spec` now produces two files: `SYNTHESIS.md` (finalized) and `BUILD.md` (the backlog).** It rewrites the interim `SYNTHESIS.md` reconcile left behind into its standing final form — or writes it from scratch in prompt-seeded / existing-codebase mode — then decomposes the build into the ordered backlog.
- **`SYNTHESIS.md` is promoted from a reconcile-only artifact to the standing "what we're building" doc.** `/metis-session-start` now loads it (and `BUILD.md` as the backlog) to orient; `/metis-plan-task` leans on it plus a task's doc links instead of `BUILD.md`'s former risk lead.
- **`CURRENT.md` gains an `Active task` block** — the pointer to the `BUILD.md` item in flight or next up — and its `Current state` block doubles as the progress ledger for an item that spans multiple tasks. `/metis-session-start` resumes from these; `/metis-init`'s stub seeds the pointer.
- **`/metis-session-end` now maintains the backlog.** It moves an item to `Built` only when the item is fully complete (its last task review-approved), advancing the active-task pointer; an item still in progress stays under `To build` with its task-level progress recorded in `CURRENT.md`. Its write scope now includes `.metis/BUILD.md`.
- **`/metis-plan-task` takes a `BUILD.md` item title, a narrower slice of an in-progress item, or free text** — and with no argument, presents the `To build` items as a pick-one selector (the active task recommended first). The first plan on an item is where its one-task-vs-several breakdown is decided: a multi-task item's first plan covers the first slice and names the rest, so session-end and later plans can track it. It reads `CURRENT.md` so a continuation plan covers what remains of an item, not work already done.
- **`/metis-implement-task` gains an over-scope guardrail** — a plan may cover one task toward a larger item; the skill implements that task and lets the scope report name what remains, rather than widening to finish the whole item in one pass.
- **`/metis-review-task` now judges regressions, not just criteria.** The reviewer checks that a diff preserves behavior it wasn't asked to change — shared code, contracts, removed guards — so a change that meets its own criteria but breaks adjacent, previously-working behavior is a failed review. Confirmed regressions reject; unresolved collateral risk is surfaced as a distinct finding. Mirrors the implementer's existing *collateral risk* stop-signal.
- **Skill and subagent references de-babied.** `reconciling-docs.md` drops the multi-pass reading procedure and "forcing function" framing for a one-line detection bar; `planning-a-task.md` drops the step-sizing arithmetic and the tests-first-vs-after tutorial (keeping the no-forced-TDD stance); `exploring-code.md` and `doing-domain-research.md` drop their "where to look, in order" how-to lists for a one-line source-of-truth stance. Metis-specific conventions, artifact shapes, output contracts, and guardrails are unchanged.

[0.6.0]: https://github.com/gsaranti/pantheon/releases/tag/metis@0.6.0

## [0.5.2] — 2026-05-28

Release smoothing `/metis-reconcile`'s artifact writes and aligning them with the documented reading method. The `.metis/` artifact shapes are unchanged; what changes is when and how the four files get written.

### Changed

- **`/metis-reconcile` now writes its artifacts across the reading passes instead of as a terminal batch.** `reconciling-docs.md` already prescribes building `INDEX.md` during the first pass and drafting `SYNTHESIS.md` as the gap-forcing summary while reading, with `CONTRADICTIONS.md`/`QUESTIONS.md` accruing as items surface — but the SKILL.md "Write scope" section had framed the four files as a write-time bundle, nudging the agent into a read-everything-then-write-everything sweep (the sequential-skim pattern the method warns against). Write scope now states the incremental cadence explicitly and tells the agent to write each artifact in its own read-then-write step.

### Fixed

- **`/metis-reconcile` no longer wastes a failed `Write` on every run.** The preflight pre-creates all four `.metis/` artifacts as stubs, so a full `Write` to `SYNTHESIS.md` (every run) or `INDEX.md` (on `STATUS=fresh`) targeted a file the session had not read — and Claude Code refuses to overwrite an unread file, failing the call before the agent re-read the stubs and retried. The SKILL.md now directs the agent to `Read` each artifact before the `Write`/`Edit` that updates it, so the first write attempt succeeds. The same instruction was ported to the Codex skill, where the extra read is harmless.

[0.5.2]: https://github.com/gsaranti/pantheon/releases/tag/metis@0.5.2

## [0.5.1] — 2026-05-28

Bug-fix release hardening the `metis-init` and `metis-reconcile` shell scripts. No skills, agents, or `.metis/` artifact shapes change behaviorally — the fixes address project names with shell-special characters, an empty `docs/` corpus, and a `/metis-init` invocation that wrongly reached for a polling tool.

### Fixed

- **`init.sh` no longer corrupts `.metis/config.yaml` when the project name contains `sed`-special characters.** The name — from `--name`, the interactive prompt, or the directory basename — was substituted into the config template with `sed`, so a value containing `&`, `|`, or `\` (e.g. a directory literally named `R&D`) silently produced a malformed `name:` line or aborted init mid-run. Templating now uses bash parameter substitution, which treats the value literally.
- **`reconcile-preflight.sh` no longer crashes on an empty `docs/`.** Expanding the empty `source_files` array under `set -u` raised `unbound variable` on bash < 4.4 (including macOS's stock bash 3.2), aborting the preflight instead of reporting `DOCS_COUNT=0`. The expansion is now empty-array-safe.
- **`/metis-init` no longer reaches for a polling/monitor tool.** The skill now states that `init.sh` is a single, sub-second, non-interactive foreground call, so the agent doesn't background or poll it — which had surfaced an `InputValidationError` for an unloaded tool.

### Changed

- Removed the dead `PROJECT_ROOT="${PWD}"` assignment from the four preflight scripts (`build-spec`, `reconcile`, `review-task`, `walk-open-items`). It was assigned but never read; `docs/` and `.metis/` resolve as paths relative to the inherited working directory. `init.sh` keeps `PROJECT_ROOT`, which it genuinely uses.

[0.5.1]: https://github.com/gsaranti/pantheon/releases/tag/metis@0.5.1

## [0.5.0] — 2026-05-23

Branding pass and structural-audit cleanup. Metis now ships proper brand identity for both runtimes — a gold-amber accent (`#E88810`) anchored on owl-and-olive iconography, a display name in Claude Code's `/plugin` picker, a composer icon and logo in the Codex marketplace card, and a pair of color themes (light + dark) that appear in `/theme` after install. No skills, agents, hooks, or on-disk `.metis/` artifacts changed behaviorally.

### Added

- **`displayName: "Metis"`** in the Claude `plugin.json` — shown in the `/plugin` picker and other UI surfaces, replacing the lowercase `name`.
- **`$schema`** pointing at the schemastore manifest URL — gives editors autocomplete and validation when working on the Claude manifest.
- **Codex brand assets** at `.codex/assets/` — `metis_icon.png` (composer icon) and `metis_logo.png` (wordmark), wired into the Codex `interface` block via `composerIcon` and `logo`. Designed in an ancient-Greek aesthetic: owl in the style of the Athenian tetradrachm, olive sprig accent, classical serif wordmark with the Greek spelling `ΜΗΤΙΣ` as a subtitle.
- **Claude Code color themes** at `.claude-code/themes/` — `metis-dark.json` and `metis-light.json`. Auto-discovered by Claude Code and surfaced as "Metis Dark" / "Metis Light" in the `/theme` picker. Both anchored on the new gold-amber brand accent.
- **`gen-metis-codex.py --check` now compares file mode bits** in addition to content. Catches permission drift that the old content-only comparison missed.

### Changed

- **`brandColor` re-anchored** from `#2C3E50` (deep blue-grey) to `#E88810` (gold-amber) in the Codex `interface` block. Matches the saturated accent in the newly designed icon artwork.

### Fixed

- **Permission drift across the `.codex/` tree.** All `.sh` files were at mode `700` (vs. source `755`) and all `.md` files were at mode `600` (vs. source `644`) — an artifact of a prior regeneration under a restrictive umask. Regenerated under a normal umask; the new `--check` mode-bit comparison will catch this if it recurs.

[0.5.0]: https://github.com/gsaranti/pantheon/releases/tag/metis@0.5.0

## [0.4.0] — 2026-05-13

Plugin restructure. The on-disk layout is reorganized so each runtime installs only its own files: `.claude-code/` is the Claude install root (everything Claude needs at runtime lives there, the Claude marketplace's `source` field points at it), and `.codex/` is the Codex install root (generated from `.claude-code/` by `gen-metis-codex.py`, with a hand-maintained `.codex-plugin/` manifest sitting beside the generated trees). Claude users no longer carry the Codex `.codex/` tree as install baggage, and vice versa. Skills become fully self-contained: each skill folder holds its own `references/` with every script it runs and every markdown reference it reads, eliminating the plugin-level `.metis/` directory. Codex `AGENTS.md` is now driven by its own block body with runtime-appropriate `$metis-*` invocation syntax instead of sharing the `CLAUDE.md` block verbatim.

This is largely an internal refactor — the skill set, subagent set, and the `.metis/` artifacts inside the user's project are unchanged. The user-visible effects show up on the next `/metis-init` (or `$metis-init` on Codex): `CLAUDE.md` and `AGENTS.md` each get a runtime-appropriate Metis block, and both gain a new "Path conventions" section that explains how skill instructions resolve their path forms.

### Added

- `agents-block.md` — Codex-flavored sibling of `claude-block.md` that drives the `AGENTS.md` block. Uses `$metis-*` invocation syntax and describes path conventions appropriate to the Codex install. `init.sh` splices `claude-block.md` into `CLAUDE.md` and `agents-block.md` into `AGENTS.md` so the two files get the right body for each runtime.
- "Path conventions" section in both block bodies. Explains the path prefixes Metis skills use: `.metis/...` and `docs/...` (project root), `${CLAUDE_PLUGIN_ROOT}/...` (plugin install — Claude only), and bare paths like `references/foo.md` (skill folder).
- `.codex-plugin/plugin.json` — Codex's per-plugin manifest, hand-maintained by the plugin author. Lives inside `.codex/` next to the generated `skills/` and `agents/` trees. `gen-metis-codex.py` writes only those two generated subdirs and never touches `.codex-plugin/`.

### Changed

- Source-of-truth tree moves under `.claude-code/`. Everything Claude loads at runtime — skills, subagents, shared references, init data assets — lives there. The Claude marketplace's `source` field points directly at it, so a Claude install bundles only that subtree. The per-plugin Claude manifest moves to `.claude-code/.claude-plugin/plugin.json`.
- The plugin-level `.metis/` directory is gone. Scripts move into the `references/` folder of the skill that calls them:
    - `init.sh` plus its four data assets (`claude-block.md`, `agents-block.md`, `version`, `config.yaml.template`) → `skills/metis-init/references/`
    - `build-spec-preflight.sh` → `skills/metis-build-spec/references/`
    - `reconcile-preflight.sh` → `skills/metis-reconcile/references/`
    - `review-task-preflight.sh` → `skills/metis-review-task/references/`
    - `walk-open-items-preflight.sh` → `skills/metis-walk-open-items/references/`
- Two single-skill references move from the shared `references/` directory into the owning skill's local `references/`:
    - `planning-a-task.md` → `skills/metis-plan-task/references/`
    - `honest-scope-reporting.md` → `skills/metis-implement-task/references/`

  The shared `references/` directory now holds only references with genuine cross-referrer reach: `command-prompts.md` (every skill) and the three subagent-only references (`doing-domain-research.md`, `exploring-code.md`, `reviewing-against-criteria.md`).
- SKILL.md path forms simplify. Scripts are addressed as bare skill-local `references/foo.sh` (no `${CLAUDE_PLUGIN_ROOT}/.../*` prefix needed); only shared markdown references still use the `${CLAUDE_PLUGIN_ROOT}/references/X.md` form.
- `init.sh` consolidated. Was: dual-layout detection (Claude plugin tree vs. Codex skill copy, each with different relative paths to its data assets). Now: a single flat layout — all four data assets sit alongside `init.sh` in `metis-init`'s `references/` folder, same in both install trees.
- Codex SKILL.md output normalizes every reference path to ``this skill's `references/X` ``. Previously, paths derived from `${CLAUDE_PLUGIN_ROOT}/.../*` got the prefix while bare skill-local `references/X` paths were left unprefixed; the Codex tree mixed both conventions in the same document.
- Codex SKILL.md and agent TOML output translates Claude's `/metis-*` slash-command references into Codex's `$metis-*` form. Applies to SKILL.md bodies, the inlined reference content in agent TOMLs, and copied shared-reference markdown — Codex addresses skills with `$`, so leaving `/` in the generated artifacts would surface the wrong invocation syntax.
- `gen-metis-codex.py` substantially simplified. The script's output is bounded to `.codex/skills/` and `.codex/agents/`; `--check` comparison is similarly scoped, so the hand-maintained `.codex-plugin/` never triggers a stale flag. Removed: the `SCRIPTS_SRC` constant, the `METIS_INIT_ASSETS` constant and its post-loop planting step, the dual-extension `(scripts|references)/` alternation in the reference regex, and the `kind == "scripts"` branch in the reference copy loop. Net ~100 lines lighter.

### Fixed

- `gen-metis-codex.py` no longer creates an empty `references/` folder for skills with neither a local `references/` in source nor any shared-reference mentions in `SKILL.md`. Previously the destination folder was mkdir'd unconditionally during port; now it's only created when there's a shared reference to drop in.

[0.4.0]: https://github.com/gsaranti/pantheon/releases/tag/v0.4.0

## [0.3.0] — 2026-05-13

### Added
- Codex plugin support. Metis now installs and runs on both Claude Code
  and Codex. A new `scripts/gen-metis-codex.py` converts the canonical
  Claude tree to the Codex-shaped `.codex/` tree on demand.
- `init.sh` now splices the Metis block into both `CLAUDE.md` and
  `AGENTS.md`, keeping them independent files so runtime-specific
  instructions outside the markers are preserved.

### Changed
- Metis ships from the Pantheon marketplace at gsaranti/pantheon.
  Install commands:
    - Claude: `/plugin marketplace add gsaranti/pantheon` then
      `/plugin install metis@pantheon`
    - Codex: `codex plugin marketplace add gsaranti/pantheon`, then
      install from the `/plugins` UI
- `command-prompts.md` consolidated into `references/` from its prior
  location in `.metis/conventions/`.

[0.3.0]: https://github.com/gsaranti/pantheon/releases/tag/v0.3.0

## [0.2.0] — 2026-05-12

Lean refactor. The runtime surface is trimmed substantially: 9 skills (was 21), 3 subagents (was 4), the on-disk state collapses to a handful of markdown files in one directory (was spread across `.metis/`, project root, `docs/`, `decisions/`, `tasks/` or `epics/`, `scratch/`). Slash commands move from `/metis:*` to `/metis-*` to avoid collision with built-in Claude Code commands.

This is a breaking change in nearly every dimension. There is no automatic migration from 0.1.x state — a 0.2.0 project starts fresh with `/metis-init`. The 0.1.x design documents are preserved in `deprecated/` for reference.

### Added

- `/metis-plan-task` takes a free-text task description rather than a task ID. The plan lives in chat by default; nothing is written to disk. Tip: run in plan mode (Shift+Tab) for Claude Code's native review UI.
- `/metis-implement-task` gains a "Knowing when to stop" redline: when the verification command fails repeatedly, the agent surfaces upstream rather than grinding on the loop. Three redline signals: (a) a fix would touch files outside the plan's expected file changes, (b) two consecutive attempts produce errors with the same root cause, (c) the fix risks breaking unrelated behavior.
- `/metis-walk-open-items` presents resolution choices with a lettered menu (`[A]` / `[B]` / `[C] type your own`) and unbounded thinking time — plain chat input, no `AskUserQuestion` timeout to worry about.
- Reconcile-time stub pre-creation: `/metis-reconcile`'s preflight creates `SYNTHESIS.md`, `INDEX.md`, `CONTRADICTIONS.md`, and `QUESTIONS.md` as stubs on first run, so Edit can target them on subsequent rereconciles rather than Write re-emitting unchanged content as output tokens.
- `metis-task-reviewer` receives a resolved `BASELINE` from `review-task-preflight.sh`, so the cascade (`main` → `master` → `origin/main` → `origin/master`) is determined in one place rather than re-derived by the subagent.

### Changed

- All slash commands renamed from `/metis:*` to `/metis-*`. The previous `/metis:init` collided with Claude Code's built-in `/init`; the new naming is unambiguous and Windows-filesystem-safe.
- All three surviving subagents prefixed: `metis-code-explorer`, `metis-domain-researcher`, `metis-task-reviewer`.
- `BUILD.md` moves from the project root into `.metis/BUILD.md`. All Metis state now lives in `.metis/`: `BUILD.md`, `CURRENT.md`, `SYNTHESIS.md`, `INDEX.md`, `CONTRADICTIONS.md`, `QUESTIONS.md`, `RESOLVED.md`, `config.yaml`. A single `rm -rf .metis/` removes everything Metis manages (plus a small delimited block in `CLAUDE.md`).
- `BUILD.md` opens with a synthesis-like entry (concise own-words explanation of what's being built) before the risk lead.
- `metis-domain-researcher` no longer writes a research note. Findings return inline; the parent applies them to the artifact that prompted the dispatch. The `docs/research/` directory and its `INDEX.md` are gone.
- Review verdicts drive manual user action (commit / merge / re-implement) rather than a task-file status transition — no task files means no status field to flip.
- Reconciliation skills (`/metis-reconcile`, `/metis-walk-open-items`) use Edit on re-runs to avoid re-emitting unchanged items as Write output. Specifically: INDEX, CONTRADICTIONS, QUESTIONS on rereconcile; per-item operations during walks.
- Open questions surfaced during a session live inline in `.metis/CURRENT.md`'s *Open questions* block. The separate `scratch/questions.md` file is gone. (`.metis/QUESTIONS.md` remains as the reconcile-owned docs-corpus gap file.)

### Removed

- 12 skills: `epic-breakdown`, `epic-retro`, `feature`, `generate-tasks`, `log-work`, `pick-task`, `promote-to-epics`, `pushback`, `rebaseline`, `scope-check`, `skeleton-plan`, `sync`. The framework no longer encodes a flat-vs-epic project layout, an explicit task backlog, or a decisions log.
- The `tasks/`, `epics/`, `decisions/`, and `scratch/` directories. No more task files, `EPIC.md`, decision entries, or `scratch/plans/<id>.md`.
- The `task-planner` subagent. Planning runs in the main session; the plan lives in chat, naturally available to the implementer.
- Frontmatter schema for tasks (`id`, `status`, `depends_on`, `touches`, `docs_refs`, `doc_hashes`, `spec_version`). No tasks means no frontmatter.
- 4 conventions: `task-format.md`, `epic-format.md`, `decision-format.md`, `frontmatter-schema.md`. Only `command-prompts.md` remains.
- 3 templates: `task.md`, `epic.md`, `decision.md`.
- 8 reference examples: `good-build-spec.md`, `good-plan.md`, `good-review.md`, `good-session-handoff.md`, `good-decision.md`, `good-decision-superseding.md`, `good-epic.md`, `good-task.md`. Textual guidance in references covers the shapes; examples added maintenance burden without clear value.
- `lib/common.sh` and all its helpers. Surviving preflights inline what they need.

### Notes

- Plans and scope reports live in chat by default — they're not artifacts. Token-cost rationale: writing a file emits the full content as output tokens (~5× input rate, uncached). When the implementer (same session) needs the plan, it's already in cache for input rates; when a future session needs it, `/metis-session-end` captures the relevant shape in `CURRENT.md`.
- The 0.1.x design history (`metis-write-rules.md`, the v0.1 handoff, the skills review) moves to `deprecated/` rather than being deleted. The directory name signals it's not current.

[0.2.0]: https://github.com/gsaranti/pantheon/releases/tag/v0.2.0

## [0.1.2] — 2026-04-28

Hotfix release. Plugin-root references, conventions, templates, and examples didn't load under Claude Code's plugin distribution because `../../references/X.md`, `../references/X.md`, and `.metis/conventions/X.md` were resolving against the user's project (where they don't exist) instead of the plugin install.

### Fixed

- All plugin-side content paths in skills, subagents, and references now use `${CLAUDE_PLUGIN_ROOT}/...` so they resolve against the plugin install:
  - SKILL → reference loads
  - Subagent → reference loads
  - Reference → convention loads
  - Reference → template loads
  - Reference → example loads
- `init.sh` no longer copies conventions, templates, or references into the user's project — that content stays in the plugin install and is referenced by absolute path. The user's `.metis/` is now minimal: `config.yaml`, `version`, `MANIFEST.md`.

### Changed

- `walk-open-items` auto-land threshold tightened. The previous "agent lands local items" rule was generalizing too liberally to API contracts, validation behavior, and cache strategies. Default is now "ask"; auto-land is reserved for filling in a specific value within a shape the corpus has already committed to.
- `walk-open-items` SKILL gained an explicit "Pacing" section requiring per-item user input rather than chaining items together.

[0.1.2]: https://github.com/gsaranti/pantheon/releases/tag/v0.1.2

## [0.1.1] — 2026-04-28

Hotfix release. v0.1.0 didn't actually work post-install; v0.1.1 does.

### Fixed

- Skill script paths now use `${CLAUDE_PLUGIN_ROOT}` so they resolve against the plugin install directory rather than the user's project. Affects all 14 skills that invoke a script.
- Preflight + utility scripts (13 of them) now use `${PWD}` as `PROJECT_ROOT` instead of computing it from `${SCRIPT_DIR}/../..` (which landed in the plugin install, not the user's project).
- `init.sh` rewritten for plugin distribution: reads templates/version from `PLUGIN_ROOT`, writes outputs to the user's project, copies `.metis/conventions/` and `.metis/templates/` into the project so skills can load them as project-relative paths.
- `.claude-plugin/plugin.json`: `author` field reshaped from a string to the documented `{ "name": ... }` object form.
- `.claude-plugin/marketplace.json`: added the documented-required top-level `owner` object; same `author` string → object fix in the embedded plugin entry.

## [0.1.0] — 2026-04-24

Initial release.

### Added

- 21 skills under `/metis:*` covering setup, doc reconciliation, build spec + backlog, the optional engineering loop, sessions, and reconciliation of work done outside Metis.
- 4 subagents (`task-planner`, `task-reviewer`, `domain-researcher`, `code-explorer`) with scoped tool restrictions.
- 17 references (10 plugin-root + 7 per-primary) carrying artifact-shape teaching.
- 5 conventions specifying canonical on-disk formats (`frontmatter-schema`, `task-format`, `epic-format`, `decision-format`, `command-prompts`).
- 14 bash scripts handling preflight checks, drift detection, and project init, with a shared `lib/common.sh` for cross-script helpers.
- Two project layouts: flat (`tasks/`) and epic (`epics/<name>/tasks/`), with `/metis:promote-to-epics` graduating one to the other.
- Drift detection via `doc_hashes` + `spec_version` baseline fields, surfaced by `/metis:rebaseline` and walked as a cascade by `/metis:sync`.
- `docs/research/` directory with INDEX-based prior-art lookup and a 60-day staleness window for the `domain-researcher` subagent.
- Four-phase canonical workflow (reconcile → build spec + backlog → skeleton → optional engineering loop), with the loop optional at every step.

### Notes

- v0.1 targets Claude Code; other harnesses are deferred.
- The engineering loop is one path; pair-programming with hand-edits + `/metis:log-work` reconciliation is equally supported.

[0.1.1]: https://github.com/gsaranti/pantheon/releases/tag/v0.1.1
[0.1.0]: https://github.com/gsaranti/pantheon/releases/tag/v0.1.0

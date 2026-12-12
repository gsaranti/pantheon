#!/usr/bin/env bash
#
# metis-review-task/references/review-task-preflight.sh
#
# Mechanical preflight for the metis-review-task skill. Resolves the exact base the
# reviewer diffs the working tree against, and reports whether there is
# anything to review.
#
# Usage: review-task-preflight.sh [<start>]
#
#   <start>  the implementer's start commit, or the literal `empty` for a
#            task that began before the repository's first commit.
#
# Output: key=value lines on stdout.
# Exits non-zero if the working directory isn't a git repository, or if a
# passed start commit doesn't resolve or is no longer an ancestor of HEAD
# (e.g. the branch was rebased) — a stale boundary would silently widen the
# review, so the skill asks for the current start commit instead.
#
# Fields emitted:
#   DIFF_BASE      what the reviewer runs `git diff <DIFF_BASE>` against:
#                    - the start commit, when one is passed;
#                    - the empty tree, when <start> is `empty` or the
#                      repository has no commits yet;
#                    - otherwise the merge-base of HEAD with the first of
#                      main, master, origin/main, origin/master that shares
#                      history with it;
#                    - otherwise HEAD (uncommitted changes only), with a
#                      warning on stderr.
#   DIFF_PRESENT   yes | no — outside any .metis/ directory, the working
#                  tree differs from DIFF_BASE or untracked files exist.
#                  Metis's own state is never task work, and a project's
#                  .metis/ can sit below the repository root.

set -euo pipefail

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  printf 'error: not in a git repository — review-task needs git to scope the review.\n' >&2
  exit 1
fi

# Work from the repository root: `git ls-files --others` only lists paths
# under the current directory.
cd "$(git rev-parse --show-toplevel)"

START="${1:-}"
EMPTY_TREE="$(git hash-object -t tree /dev/null)"
HAS_HEAD=no
git rev-parse --verify --quiet HEAD >/dev/null 2>&1 && HAS_HEAD=yes

# -- resolve the diff base ---------------------------------------------------

DIFF_BASE=""
if [[ "$START" == "empty" ]]; then
  DIFF_BASE="$EMPTY_TREE"
elif [[ -n "$START" ]]; then
  if ! git rev-parse --verify --quiet "${START}^{commit}" >/dev/null 2>&1; then
    printf 'error: start commit %s does not resolve to a commit in this repository.\n' "$START" >&2
    exit 1
  fi
  if [[ "$HAS_HEAD" == no ]] || ! git merge-base --is-ancestor "$START" HEAD; then
    printf 'error: start commit %s is not an ancestor of HEAD — the branch was likely rebased or switched. Pass the commit this task now starts from.\n' "$START" >&2
    exit 1
  fi
  DIFF_BASE="$(git rev-parse "${START}^{commit}")"
elif [[ "$HAS_HEAD" == no ]]; then
  DIFF_BASE="$EMPTY_TREE"
else
  for candidate in main master origin/main origin/master; do
    if git rev-parse --verify --quiet "$candidate" >/dev/null 2>&1; then
      mb="$(git merge-base "$candidate" HEAD 2>/dev/null || true)"
      if [[ -n "$mb" ]]; then
        DIFF_BASE="$mb"
        break
      fi
    fi
  done
  if [[ -z "$DIFF_BASE" ]]; then
    DIFF_BASE="$(git rev-parse HEAD)"
    printf 'warning: no main/master branch shares history with HEAD — only uncommitted changes are in scope. Pass the start commit to include committed work.\n' >&2
  fi
fi

# -- detect any diff to review ----------------------------------------------
# Checks exactly what the reviewer reads: the working tree against DIFF_BASE
# (`git diff`), plus untracked files (`git ls-files`, which ignores a
# status.showUntrackedFiles=no setting) — both excluding every .metis/ dir.
# `git status` would disagree with the reviewer — e.g. a staged edit later
# undone in the working tree.

DIFF_PRESENT=no
rc=0
git diff --quiet "$DIFF_BASE" -- . ':(exclude,glob)**/.metis/**' || rc=$?
case "$rc" in
  0) ;;
  1) DIFF_PRESENT=yes ;;
  *) printf 'error: git diff against %s failed (exit %s).\n' "$DIFF_BASE" "$rc" >&2; exit 1 ;;
esac
if [[ "$DIFF_PRESENT" == no && -n "$(git ls-files --others --exclude-standard -- . ':(exclude,glob)**/.metis/**')" ]]; then
  DIFF_PRESENT=yes
fi

cat <<EOF
DIFF_BASE=$DIFF_BASE
DIFF_PRESENT=$DIFF_PRESENT
EOF

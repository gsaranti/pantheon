#!/usr/bin/env bash
#
# metis-review-task/references/review-task-preflight.sh
#
# Mechanical preflight for /metis-review-task. Resolves the baseline the
# implementation is reviewed against, and reports whether the working tree
# or branch has changes to review.
#
# Usage: review-task-preflight.sh [<start-commit>]
#
# Output: key=value lines on stdout.
# Exits non-zero if the working directory isn't a git repository, or if a
# start commit is passed that doesn't resolve to a commit.
#
# Fields emitted:
#   BASELINE        the start commit when one is passed (the commit the task's
#                   implementation began from). Otherwise the first existing
#                   branch from the cascade main, master, origin/main,
#                   origin/master. Empty if none of the four exist.
#   DIFF_PRESENT    yes | no — uncommitted changes (staged, unstaged, or
#                   untracked) OR commits ahead of BASELINE.

set -euo pipefail

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  printf 'error: not in a git repository — /metis-review-task needs git to scope the review.\n' >&2
  exit 1
fi

START="${1:-}"

# -- resolve baseline --------------------------------------------------------
# A passed start commit wins: it bounds the review to this task even when
# earlier tasks of the same item are committed on the branch. Otherwise the
# first branch from the cascade that exists. Empty if none do — the subagent
# then falls back to reviewing uncommitted changes only.

BASELINE=""
if [[ -n "$START" ]]; then
  if ! git rev-parse --verify --quiet "${START}^{commit}" >/dev/null 2>&1; then
    printf 'error: start commit %s does not resolve to a commit in this repository.\n' "$START" >&2
    exit 1
  fi
  BASELINE="$START"
else
  for candidate in main master origin/main origin/master; do
    if git rev-parse --verify --quiet "$candidate" >/dev/null 2>&1; then
      BASELINE="$candidate"
      break
    fi
  done
fi

# -- detect any diff to review ----------------------------------------------
# Presence is the union of (uncommitted changes, untracked included) and
# (commits ahead of BASELINE).

DIFF_PRESENT=no
if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
  DIFF_PRESENT=yes
elif [[ -n "$BASELINE" ]]; then
  head_commits=$(git rev-list --count "${BASELINE}..HEAD" 2>/dev/null || echo 0)
  [[ "$head_commits" -gt 0 ]] && DIFF_PRESENT=yes
fi

cat <<EOF
BASELINE=$BASELINE
DIFF_PRESENT=$DIFF_PRESENT
EOF

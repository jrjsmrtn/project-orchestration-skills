#!/usr/bin/env bash
# Every row of the plan's "## De-risk" table must end in a verdict: viable, reshaped, rejected or none.
#   `none` records a deliverable with no premise to test (a pure rename, a documented one-line fix); give the reason
#   in the Premise cell.
#   usage: scripts/check-derisk.sh docs/sprints/sprint-NNNN-plan.md
# Exit: 0 section present, >=1 row, every row has a verdict | 1 otherwise | 2 no such file
# Windows line endings and spaces after a table row are ignored.
set -u
f="${1:-}"
[ -f "$f" ] || {
  echo "FAIL: no such plan '$f'" >&2
  exit 2
}
grep -q '^## De-risk' "$f" || {
  echo "FAIL: $f has no '## De-risk' section" >&2
  exit 1
}
rows=$(tr -d '\r' <"$f" | awk '/^## De-risk/{s=1;next} /^## /{s=0} s && /^\|/ && !/^\|[-: |]+\|[[:space:]]*$/' | tail -n +2) # drop the header row
[ -n "$rows" ] || {
  echo "FAIL: '## De-risk' has no rows — state one, or, with no premise to test, a row with verdict none and the reason in the Premise cell" >&2
  exit 1
}
bad=$(printf '%s\n' "$rows" | grep -viE '\|[[:space:]]*(viable|reshaped|rejected|none)[[:space:]]*\|?[[:space:]]*$' || true)
if [ -n "$bad" ]; then
  echo "FAIL: De-risk rows without a verdict (viable | reshaped | rejected | none):" >&2
  printf '%s\n' "$bad" >&2
  exit 1
fi
echo "De-risk: $(printf '%s\n' "$rows" | grep -c .) row(s), each with a verdict"

#!/usr/bin/env bash
# usage: derisk.test.sh SCRIPT
# Writes sprint plans with one fault each and asserts check-derisk.sh reports it with the right exit code.
K=$1; fails=0
t(){ name=$1; want=$2; pat=$3; shift 3; out=$("$@" 2>&1); rc=$?; res=PASS; [ $rc -eq "$want" ] || res="BAD-RC($rc)"
  if [ "${pat:0:1}" = "!" ]; then echo "$out" | grep -qE "${pat:1}" && res="$res+UNEXPECTED-MATCH"; else echo "$out" | grep -qE "$pat" || res="$res+MISSING-MATCH"; fi
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails+1)); echo "$out" | head -6 | sed 's/^/      /'; }; }
T=$(mktemp -d) || exit 1
[ -d "$T" ] || exit 1
cd "$T" || exit 1
SEP='|---|---|---|---|---|'
# plan SEPARATOR ROW...: a plan whose De-risk table has that separator and those rows, then a Deliverables section
plan(){ sep=$1; shift
  { printf '# Plan\n\n## De-risk\n\n| Deliverable | Premise | Probe | Result | Verdict |\n%s\n' "$sep"; printf '%s\n' "$@"; printf '\n## Deliverables\n\nbody\n'; } > p.md; }
R(){ $K p.md; }

plan "$SEP" '| 1 | p | q | r | viable |'; t "good: one row" 0 'De-risk: 1 row\(s\), each with a verdict' R
plan "$SEP" '| 1 | p | q | r | reshaped |'; t "good: reshaped" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | rejected |'; t "good: rejected" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | Viable |'; t "good: the verdict ignores case" 0 'each with a verdict' R
plan "$SEP" '| 1 | no premise: a pure rename | n/a | n/a | none |'; t "good: none, a deliverable with no premise to test" 0 'De-risk: 1 row\(s\), each with a verdict' R
plan "$SEP" '| 1 | no premise: a pure rename | n/a | n/a | None |'; t "good: none ignores case" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |' '| 2 | no premise: a documented one-line fix | n/a | n/a | none |'; t "good: none beside a probed row" 0 '2 row\(s\)' R
plan "$SEP" '| none: a pure rename |'; t "none: <reason> in the first cell is still not a verdict" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | nonexistent |'; t "a verdict that merely begins with none" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | none yet |'; t "none with words after it" 1 'rows without a verdict' R
plan "$SEP" '| 1 | none | q | r |'; t "none in a cell that is not the last" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | viable / reshaped / rejected / none |'; t "the template's four-way placeholder is not a verdict" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r |'; t "the failure names all four verdicts" 1 'viable \| reshaped \| rejected \| none' R
plan "$SEP"; t "the no-rows message says how to record no premise" 1 'verdict none' R
plan "$SEP" '| 1 | p | q | r | viable'; t "good: no closing pipe" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |   '; t "good: spaces after the last pipe" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |' '| 2 | p | q | r | reshaped |' '| 3 | p | q | r | rejected |'; t "good: every row is counted" 0 '3 row\(s\)' R
plan '|:---|---:|:---:|---|---|' '| 1 | p | q | r | viable |'; t "good: a separator with alignment colons" 0 'each with a verdict' R
plan '| --- | --- | --- | --- | --- |' '| 1 | p | q | r | viable |'; t "good: a separator with spaces" 0 'each with a verdict' R
plan '|---|---|---|---|---| ' '| 1 | p | q | r | viable |'; t "good: a separator with a trailing space" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |'; sed -i.b 's/$/\r/' p.md; t "good: Windows line endings" 0 'each with a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |' '| 2 | p | q | r |'; t "a row without a verdict" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | viable |' '| 2 | p | q | r |'; t "the row without a verdict is shown" 1 '\| 2 \| p \| q \| r \|' R
plan "$SEP" '| 1 | p | q | r | viable |' '| 2 | p | q | r |'; t "a row with a verdict is not shown as a fault" 1 '!\| 1 \| p' R
plan "$SEP" '| 1 | p | q | r |  |'; t "an empty verdict cell" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | viable | maybe |'; t "the verdict must be the last cell" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | not viable |'; t "not viable is not a verdict" 1 'rows without a verdict' R
plan "$SEP" '| 1 | p | q | r | viable / reshaped / rejected |'; t "the template's own placeholder is not a verdict" 1 'rows without a verdict' R
printf '# Plan\n\n## Deliverables\n\nbody\n' > p.md; t "no De-risk section" 1 "no '## De-risk' section" R
plan "$SEP"; t "a header and no rows" 1 'has no rows' R
printf '# Plan\n\n## De-risk\n\nNothing to probe.\n\n## Deliverables\n' > p.md; t "a section with no table" 1 'has no rows' R
plan "$SEP" '| 1 | p | q | r | viable |'; printf '\n| a | b |\n|---|---|\n| no | verdict |\n' >> p.md; t "good: a table in a later section is not read" 0 'each with a verdict' R
printf '# Plan\n\n| a | b |\n|---|---|\n| no | verdict |\n\n## De-risk\n\n| D | P | Pr | R | V |\n|---|---|---|---|---|\n| 1 | p | q | r | viable |\n' > p.md; t "good: a table before the section is not read" 0 'each with a verdict' R
printf '# Plan\n\n## De-risk\n\n| D | P | Pr | R | V |\n|---|---|---|---|---|\n| 1 | p | q | r | viable |\n\n### Notes\n\n| 2 | p | q | r |\n\n## Next\n' > p.md; t "a ### subheading does not end the section" 1 'rows without a verdict' R
t "no such file" 2 "no such plan 'missing.md'" $K missing.md
t "no argument" 2 'no such plan' $K
echo "failures: $fails"; exit $((fails > 0))

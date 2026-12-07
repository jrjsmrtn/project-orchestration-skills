#!/usr/bin/env bash
# usage: tests/references.test.sh      run from anywhere; exits non-zero if scripts/check-references.sh misses a planted fault.
# Each case builds a throwaway plugin tree from a good one, plants one fault, and asserts the exit code and the message.
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here"); S=$root/scripts/check-references.sh
fails=0; T=$(mktemp -d "${TMPDIR:-/tmp}/refs.XXXXXX"); trap 'rm -rf "$T"' EXIT
HEADS=("Toolchain floor and build version" "Formatting and \`.editorconfig\`" "Dependency audit" "Lockfile and frozen install" "Hook configuration" "CI audit job")
mk() { # dir [skip-heading] [date]  — a good one-skill tree with go.md
  d=$1; rm -rf "$d"; mkdir -p "$d/skills/s/references"
  printf '# S\n\n| Go | [references/go.md](references/go.md) |\n' > "$d/skills/s/SKILL.md"
  { printf -- '---\nlast-reviewed: %s\nsources:\n  - https://example.org\n---\n# Go\n' "${3:-2026-12-01}"
    for h in "${HEADS[@]}"; do [ "$h" = "${2:-}" ] || printf '\n## %s\n\ntext\n' "$h"; done; } > "$d/skills/s/references/go.md"
}
t() { # name want-rc pattern dir [extra args]
  name=$1; want=$2; pat=$3; d=$4; shift 4
  out=$("$S" --root "$d" --today 2026-12-07 "$@" 2>&1); rc=$?
  res=PASS; [ $rc -eq "$want" ] || res="BAD-RC($rc)"
  if [ "${pat:0:1}" = "!" ]; then printf '%s' "$out" | grep -qE "${pat:1}" && res="$res+UNEXPECTED-MATCH"
  else printf '%s' "$out" | grep -qE "$pat" || res="$res+MISSING-MATCH"; fi
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails + 1)); printf '%s\n' "$out" | head -5 | sed 's/^/      /'; }
}
mk "$T/good";                           t "a good tree passes" 0 'ok +s/references/go.md' "$T/good"
mk "$T/h" "Dependency audit";           t "a missing heading fails and is named" 1 'no "## Dependency audit" heading' "$T/h"
mk "$T/u"; rm "$T/u/skills/s/references/go.md"; mk "$T/u"; printf '# S\n' > "$T/u/skills/s/SKILL.md"
                                        t "a file with no table row fails" 1 'go.md is not linked' "$T/u"
mk "$T/l"; printf '# S\n\n(references/go.md) (references/rust.md)\n' > "$T/l/skills/s/SKILL.md"
                                        t "a row with no file fails" 1 'links references/rust.md, which does not exist' "$T/l"
mk "$T/o" "" 2026-04-25;                t "a stale file fails" 1 'last reviewed 2026-04-25, 226 days' "$T/o"
mk "$T/f" "" 2027-01-01;                t "a future date fails" 1 'days after 2026-12-07' "$T/f"
mk "$T/n"; sed -i.bak '/^last-reviewed/d' "$T/n/skills/s/references/go.md"
                                        t "no date fails" 1 'no last-reviewed date' "$T/n"
mk "$T/b" "" 2026-13-45;                t "an invalid date fails" 1 'not a valid' "$T/b"
mk "$T/e"; rm "$T/e/skills/s/references/go.md"
                                        t "nothing to check is not a pass" 2 'nothing was checked' "$T/e"
t "a bad option is a usage error" 2 'usage' "$T/good" --days x
t "the real tree passes" 0 'ok +setup-git-hooks/references/go.md' "$root" --today "$(date +%F)"
echo "references failures: $fails"; exit $fails

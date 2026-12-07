#!/usr/bin/env bash
# usage: skill-params.test.sh
# Claude Code rewrites $0, $1, $2 ... in a SKILL.md body with the arguments the skill was invoked with, counting from
# zero, so a shell snippet that reads "$1" reaches the agent with a word from the user's request in its place
# (measured 2026-12-07: "$1" became "lefthook", and $0 became the first word). ${1}, $@, $* and \$1 are left alone.
# This asserts that no skill body carries a bare positional parameter, and that the check itself can fail.
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here"); fails=0
# bare = a dollar sign and a digit, not preceded by a backslash. "$$1" is bare too: the second dollar sign is.
bare() { grep -nE '(^|[^\\])\$[0-9]' "$@"; }
t(){ name=$1; want=$2; shift 2; out=$("$@" 2>&1); rc=$?; res=PASS; [ $rc -eq "$want" ] || res="BAD-RC($rc)"
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails+1)); echo "$out" | head -6 | sed 's/^/      /'; }; }
T=$(mktemp -d) || exit 1
[ -d "$T" ] || exit 1
trap 'rm -rf "$T"' EXIT
f=$T/SKILL.md
for s in 'msg_file="$1"' 'echo "$2 gate"' '. "$(dirname "$0")/x.sh"' 'tool=$1' 'x=$$1' 'a $3 b' "awk '{print \$4}'" '$9'; do
  printf '%s\n' "$s" > "$f"; t "a bare parameter is found: $s" 0 bare "$f"
done
for s in 'msg_file="${1}"' 'for a in "$@"; do :; done' 'echo "$*"' 'msg_file="\$1"' 'cost is $ARGUMENTS_NOT_USED' 'price: 5 dollars' 'export HOME=$HOME'; do
  printf '%s\n' "$s" > "$f"; t "not flagged: $s" 1 bare "$f"
done
# the real skills: grep exits 1 when it finds nothing, which is the pass
t "no SKILL.md under skills/ carries a bare positional parameter" 1 bare "$root"/skills/*/SKILL.md
echo "skill-params failures: $fails"; [ $fails -eq 0 ]

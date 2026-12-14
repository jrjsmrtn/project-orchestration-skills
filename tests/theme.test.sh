#!/usr/bin/env bash
# usage: tests/theme.test.sh      run from anywhere; exits non-zero if the vendored theme drifted or the check is blind.
# Checks docs/presentation/theme/throughline-dark.css against the throughline release its README names. A copy of
# a generated file must name the tag it came from (DiagramAsCode workspace ADR-0004), or nothing can say it is behind:
#   1. the README names a throughline tag and a SHA-256, and the file has that SHA-256;
#   2. with THROUGHLINE=/path/to/a/throughline/checkout, the file is that tag's dist/marp file, and no later tag
#      changed it. Without THROUGHLINE this step is skipped, and the run says so.
# It then plants one fault of each kind in a throwaway copy and asserts the check reports it.
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
css=throughline-dark.css
fails=0

sha() { shasum -a 256 "$1" | cut -d' ' -f1; }

# check_theme DIR [THROUGHLINE]: prints one FAIL line per fault; returns the number found.
check_theme() {
  local dir=$1 tl=${2:-} n=0 tag want got t
  # shellcheck disable=SC2016  # backticks in the patterns are literal
  tag=$(grep -oE 'throughline `v[0-9]+\.[0-9]+\.[0-9]+`' "$dir/README.md" | head -1 | grep -oE 'v[0-9.]+')
  # shellcheck disable=SC2016
  want=$(grep -oE 'SHA-256 `[0-9a-f]{64}`' "$dir/README.md" | head -1 | grep -oE '[0-9a-f]{64}')
  [ -n "$tag" ] || { echo "FAIL: $dir/README.md names no throughline tag"; return 1; }
  [ -n "$want" ] || { echo "FAIL: $dir/README.md records no SHA-256"; return 1; }
  got=$(sha "$dir/$css")
  [ "$got" = "$want" ] || { echo "FAIL: $css has SHA-256 $got, the README records $want"; n=$((n + 1)); }
  if [ -z "$tl" ]; then
    echo "SKIP: THROUGHLINE not set -- $css not compared with throughline $tag"
    return $n
  fi
  git -C "$tl" cat-file -e "$tag:dist/marp/$css" 2>/dev/null || { echo "FAIL: throughline $tag has no dist/marp/$css"; return $((n + 1)); }
  git -C "$tl" show "$tag:dist/marp/$css" | cmp -s - "$dir/$css" || { echo "FAIL: $css is not throughline $tag's file"; n=$((n + 1)); }
  for t in $(git -C "$tl" tag --list 'v*' --sort=v:refname | awk -v t="$tag" 'later; $0 == t { later = 1 }'); do
    git -C "$tl" show "$t:dist/marp/$css" 2>/dev/null | cmp -s - "$dir/$css" || {
      echo "FAIL: throughline $t changes $css; refresh the copy from it"
      n=$((n + 1))
      break
    }
  done
  [ $n -eq 0 ] && echo "ok: $css is throughline $tag's file, and no later tag changed it"
  return $n
}

echo "-- the vendored theme"
check_theme "$root/docs/presentation/theme" "${THROUGHLINE:-}" || fails=$((fails + 1))

# Planted faults: each must be reported, or the check is blind to it.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
expect() { # label pattern dir [throughline]
  local out
  out=$(check_theme "$3" "${4:-}")
  if printf '%s\n' "$out" | grep -qF -- "$2"; then echo "ok: reports $1"; else
    echo "BLIND: did not report $1 (got: $out)"
    fails=$((fails + 1))
  fi
}
copy() { mkdir -p "$tmp/$1" && cp "$root/docs/presentation/theme/README.md" "$root/docs/presentation/theme/$css" "$tmp/$1/"; }
record() { # dir tag file: rewrite the README to name this tag and this file's hash
  sed -E -i.bak -e "s/throughline \`v[0-9.]+\`/throughline \`$2\`/" -e "s/SHA-256 \`[0-9a-f]{64}\`/SHA-256 \`$(sha "$3")\`/" "$1/README.md"
}

copy edited && printf '/* hand edit */\n' >>"$tmp/edited/$css"
expect "a file that no longer has its recorded hash" "has SHA-256" "$tmp/edited"
copy untagged && sed -i.bak -E 's/throughline `v[0-9.]+`/throughline/' "$tmp/untagged/README.md"
expect "a README that names no tag" "names no throughline tag" "$tmp/untagged"

# A throughline stand-in with two releases of the file.
tl=$tmp/throughline
mkdir -p "$tl/dist/marp"
g() { git -C "$tl" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false -c tag.gpgsign=false -c core.hooksPath=/dev/null "$@" >/dev/null; }
g init -q
printf 'one\n' >"$tl/dist/marp/$css" && g add -A && g commit -qm one && g tag v0.0.1
printf 'two\n' >"$tl/dist/marp/$css" && g add -A && g commit -qm two && g tag v0.0.2

copy stale && printf 'one\n' >"$tmp/stale/$css" && record "$tmp/stale" v0.0.1 "$tmp/stale/$css"
expect "a later tag that changed the file" "throughline v0.0.2 changes" "$tmp/stale" "$tl"
copy mislabelled && printf 'one\n' >"$tmp/mislabelled/$css" && record "$tmp/mislabelled" v0.0.2 "$tmp/mislabelled/$css"
expect "a file that is not its tag's file" "is not throughline v0.0.2's file" "$tmp/mislabelled" "$tl"
copy current && printf 'two\n' >"$tmp/current/$css" && record "$tmp/current" v0.0.2 "$tmp/current/$css"
if out=$(check_theme "$tmp/current" "$tl"); then echo "ok: passes a copy of the latest tag"; else
  echo "WRONG: failed a copy of the latest tag (got: $out)"
  fails=$((fails + 1))
fi

echo "theme.test.sh: $fails failure(s)"
exit $fails

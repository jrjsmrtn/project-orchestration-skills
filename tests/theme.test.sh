#!/usr/bin/env bash
# usage: tests/theme.test.sh      run from anywhere; exits non-zero if the vendored theme drifted or the check is blind.
# Checks the files in docs/presentation/theme/ against the throughline release their README names. A copy of a
# generated file must name the tag it came from (DiagramAsCode workspace ADR-0004), or nothing can say it is behind:
#   1. the README names one throughline tag and, per file, the dist/ path it came from and its SHA-256; each file
#      has that SHA-256, and every file in the directory is recorded;
#   2. with THROUGHLINE=/path/to/a/throughline/checkout, each file is that tag's dist/ file, and no later tag
#      changed it. Without THROUGHLINE this step is skipped, and the run says so.
# It then plants one fault of each kind in a throwaway copy and asserts the check reports it.
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
theme=$root/docs/presentation/theme
fails=0

sha() { shasum -a 256 "$1" | cut -d' ' -f1; }

# entries DIR: one line per recorded file, "FILE DIST-PATH SHA-256".
entries() {
  # shellcheck disable=SC2016  # backticks in the pattern are literal
  sed -nE 's/^ *- `([^`]+)` from `dist\/([^`]+)`, SHA-256 `([0-9a-f]{64})`.*/\1 \2 \3/p' "$1/README.md"
}

# check_theme DIR [THROUGHLINE]: prints one FAIL line per fault; returns the number found.
check_theme() {
  local dir=$1 tl=${2:-} n=0 tag list file dist want got t recorded present
  # shellcheck disable=SC2016
  tag=$(grep -oE 'throughline `v[0-9]+\.[0-9]+\.[0-9]+`' "$dir/README.md" | head -1 | grep -oE 'v[0-9.]+')
  [ -n "$tag" ] || { echo "FAIL: $dir/README.md names no throughline tag"; return 1; }
  list=$(entries "$dir")
  [ -n "$list" ] || { echo "FAIL: $dir/README.md records no file with its SHA-256"; return 1; }
  # Every file but the README must be recorded, or a new copy escapes the check.
  recorded=$(printf '%s\n' "$list" | cut -d' ' -f1 | sort)
  present=$(cd "$dir" && find . -type f ! -name README.md ! -name '*.bak' ! -name .DS_Store | sed 's|^\./||' | sort)
  for file in $present; do
    printf '%s\n' "$recorded" | grep -qxF -- "$file" && continue
    echo "FAIL: $file is in the theme directory but not recorded in its README"
    n=$((n + 1))
  done
  while read -r file dist want; do
    [ -f "$dir/$file" ] || { echo "FAIL: $file is recorded but missing"; n=$((n + 1)); continue; }
    got=$(sha "$dir/$file")
    [ "$got" = "$want" ] || { echo "FAIL: $file has SHA-256 $got, the README records $want"; n=$((n + 1)); }
    if [ -z "$tl" ]; then
      echo "SKIP: THROUGHLINE not set -- $file not compared with throughline $tag"
      continue
    fi
    git -C "$tl" cat-file -e "$tag:dist/$dist" 2>/dev/null || { echo "FAIL: throughline $tag has no dist/$dist"; n=$((n + 1)); continue; }
    git -C "$tl" show "$tag:dist/$dist" | cmp -s - "$dir/$file" || { echo "FAIL: $file is not throughline $tag's dist/$dist"; n=$((n + 1)); continue; }
    for t in $(git -C "$tl" tag --list 'v*' --sort=v:refname | awk -v t="$tag" 'later; $0 == t { later = 1 }'); do
      git -C "$tl" show "$t:dist/$dist" 2>/dev/null | cmp -s - "$dir/$file" || {
        echo "FAIL: throughline $t changes dist/$dist; refresh $file from it"
        n=$((n + 1))
        continue 2
      }
    done
    echo "ok: $file is throughline $tag's dist/$dist, and no later tag changed it"
  done <<<"$list"
  return $n
}

echo "-- the vendored theme"
check_theme "$theme" "${THROUGHLINE:-}" || fails=$((fails + 1))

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
copy() { mkdir -p "$tmp/$1" && cp -R "$theme/." "$tmp/$1/" && rm -f "$tmp/$1/.DS_Store"; }
pele=pele/throughline-dark.css
record() { # dir tag: rewrite the README to name this tag and each file's current hash
  local file dist want
  sed -E -i.bak -e "s/throughline \`v[0-9.]+\`/throughline \`$2\`/" "$1/README.md"
  while read -r file dist want; do
    sed -i.bak -e "s/$want/$(sha "$1/$file")/" "$1/README.md"
  done <<<"$(entries "$1")"
}

copy edited && printf '/* hand edit */\n' >>"$tmp/edited/$pele"
expect "a file that no longer has its recorded hash" "$pele has SHA-256" "$tmp/edited"
copy missing && rm "$tmp/missing/$pele"
expect "a recorded file that is missing" "$pele is recorded but missing" "$tmp/missing"
copy extra && printf 'x\n' >"$tmp/extra/pele/throughline-light.css"
expect "a file nobody recorded" "pele/throughline-light.css is in the theme directory but not recorded" "$tmp/extra"
# shellcheck disable=SC2016  # backticks in the pattern are literal
copy untagged && sed -i.bak -E 's/throughline `v[0-9.]+`/throughline/' "$tmp/untagged/README.md"
expect "a README that names no tag" "names no throughline tag" "$tmp/untagged"
# shellcheck disable=SC2016
copy unrecorded && sed -i.bak -E 's/, SHA-256 `[0-9a-f]{64}`//' "$tmp/unrecorded/README.md"
expect "a README that records no hash" "records no file" "$tmp/unrecorded"

# A throughline stand-in with two releases. Only the Pele file changes between them.
tl=$tmp/throughline
mkdir -p "$tl/dist/marp" "$tl/dist/pele"
g() { git -C "$tl" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false -c tag.gpgsign=false -c core.hooksPath=/dev/null "$@" >/dev/null; }
g init -q
printf 'marp\n' >"$tl/dist/marp/throughline-dark.css"
printf 'one\n' >"$tl/dist/pele/throughline-dark.css" && g add -A && g commit -qm one && g tag v0.0.1
printf 'two\n' >"$tl/dist/pele/throughline-dark.css" && g add -A && g commit -qm two && g tag v0.0.2
stand_in() { # name tag pele-content
  copy "$1" && printf 'marp\n' >"$tmp/$1/throughline-dark.css" && printf '%s\n' "$3" >"$tmp/$1/$pele"
  record "$tmp/$1" "$2"
}

stand_in stale v0.0.1 one
expect "a later tag that changed a file" "throughline v0.0.2 changes dist/pele/throughline-dark.css" "$tmp/stale" "$tl"
stand_in mislabelled v0.0.2 one
expect "a file that is not its tag's file" "$pele is not throughline v0.0.2's" "$tmp/mislabelled" "$tl"
stand_in current v0.0.2 two
if out=$(check_theme "$tmp/current" "$tl"); then echo "ok: passes a copy of the latest tag"; else
  echo "WRONG: failed a copy of the latest tag (got: $out)"
  fails=$((fails + 1))
fi

echo "theme.test.sh: $fails failure(s)"
exit $fails

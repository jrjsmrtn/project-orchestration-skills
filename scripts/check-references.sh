#!/usr/bin/env bash
# scripts/check-references.sh — every skills/*/references/*.md is listed, complete and fresh.
#   usage: scripts/check-references.sh [--root DIR] [--today YYYY-MM-DD] [--days N]
#   Run it in the plugin repository: the reference files are the skill's own, not the target project's.
#   exit: 0 all pass | 1 a check failed | 2 usage error, or no reference file found (a checker that checked nothing must not pass)
# For each skill that has a references/ directory:
#   table      its SKILL.md links every reference file as (references/NAME.md), and links no file that is missing
#   headings   each file has every heading in HEADINGS below, in any order (level 2, exact text)
#   fresh      each file has `last-reviewed: YYYY-MM-DD` in its frontmatter, not in the future and at most N days old
#              (default 182). Re-reviewing means re-checking the file's claims against its sources, then moving the date.
set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
today=$(date +%F)
limit=182
HEADINGS=(
  "Toolchain floor and build version"
  "Formatting and \`.editorconfig\`"
  "Dependency audit"
  "Lockfile and frozen install"
  "Hook configuration"
  "CI audit job"
)
usage() {
  echo "usage: $0 [--root DIR] [--today YYYY-MM-DD] [--days N]" >&2
  exit 2
}
while [ $# -gt 0 ]; do
  case "$1" in
    --root)
      [ $# -ge 2 ] || usage
      root=$2
      shift 2
      ;;
    --today)
      [ $# -ge 2 ] || usage
      today=$2
      shift 2
      ;;
    --days)
      [ $# -ge 2 ] || usage
      limit=$2
      shift 2
      ;;
    *) usage ;;
  esac
done
case "$today" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) usage ;; esac
case "$limit" in '' | *[!0-9]*) usage ;; esac

fail=0
n=0
for dir in "$root"/skills/*/references; do
  [ -d "$dir" ] || continue
  skill=$(dirname "$dir")
  md=$skill/SKILL.md
  sname=$(basename "$skill")
  [ -f "$md" ] || {
    echo "FAIL  $sname has references/ but no SKILL.md"
    fail=1
    continue
  }
  # table: links in SKILL.md to references/NAME.md
  linked=$(grep -oE '\(references/[A-Za-z0-9._-]+\.md[)#]' "$md" | sed -E 's#^\(references/##; s#[)#]$##' | sort -u)
  for name in $linked; do
    [ -f "$dir/$name" ] || {
      echo "FAIL  $sname/SKILL.md links references/$name, which does not exist"
      fail=1
    }
  done
  for f in "$dir"/*.md; do
    [ -f "$f" ] || continue
    n=$((n + 1))
    name=$(basename "$f")
    rel=$sname/references/$name
    printf '%s\n' "$linked" | grep -qxF "$name" || {
      echo "FAIL  $rel is not linked from $sname/SKILL.md"
      fail=1
    }
    for h in "${HEADINGS[@]}"; do
      grep -qxF "## $h" "$f" || {
        echo "FAIL  $rel has no \"## $h\" heading"
        fail=1
      }
    done
    d=$(awk 'NR==1 && $0!="---" { exit } NR>1 && $0=="---" { exit } /^last-reviewed:/ { sub(/^last-reviewed:[ \t]*/, ""); sub(/[ \t].*/, ""); print; exit }' "$f")
    if [ -z "$d" ]; then
      echo "FAIL  $rel has no last-reviewed date in its frontmatter"
      fail=1
      continue
    fi
    res=$(awk -v d="$d" -v t="$today" -v limit="$limit" '
      function days(s,   a, y, m, dd, era, yoe, doy, doe) {
        if (s !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) return "bad"
        split(s, a, "-"); y = a[1] + 0; m = a[2] + 0; dd = a[3] + 0
        if (m < 1 || m > 12 || dd < 1 || dd > 31) return "bad"
        if (m <= 2) y--
        era = int(y / 400); yoe = y - era * 400
        doy = int((153 * (m + (m > 2 ? -3 : 9)) + 2) / 5) + dd - 1
        doe = yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy
        return era * 146097 + doe
      }
      BEGIN { a = days(d); b = days(t)
        if (a == "bad") { print "bad"; exit }
        age = b - a
        if (age < 0) print "future " (-age); else if (age > limit) print "stale " age; else print "fresh " age }')
    case "$res" in
      bad)
        echo "FAIL  $rel: last-reviewed '$d' is not a valid YYYY-MM-DD date"
        fail=1
        ;;
      future*)
        echo "FAIL  $rel: last-reviewed $d is ${res#future } days after $today"
        fail=1
        ;;
      stale*)
        echo "FAIL  $rel: last reviewed $d, ${res#stale } days before $today (limit $limit): re-check it against its sources, then move the date"
        fail=1
        ;;
      fresh*) echo "ok    $rel: listed, complete, reviewed ${res#fresh } days before $today" ;;
    esac
  done
done
[ "$n" -gt 0 ] || {
  echo "FAIL  no skills/*/references/*.md under $root — nothing was checked" >&2
  exit 2
}
exit "$fail"

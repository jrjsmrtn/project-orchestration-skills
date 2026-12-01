#!/usr/bin/env bash
# scripts/check-audience-trace.sh — the audience registry's traceability, checked instead of ticked.
#   usage: scripts/check-audience-trace.sh [--generated DIR]       run from the repository root
#   Reads docs/reference/audience-registry.md and checks three things:
#     1. every Gherkin scenario under features/ carries a registry ID (@audience:A1, on the scenario, its
#        Rule or its Feature), no tag names an ID the registry lacks, and every audience has the artifacts
#        its "Derived Artifacts" cell names (BDD, Tutorial, Howto, Reference, Explanation); a cell that
#        names none falls back to its Category (Primary: BDD + Tutorial, Integration: BDD + Reference,
#        Operational: BDD + Howto, Contribution: Explanation);
#     2. every page in docs/{tutorials,howto,how-to,reference,explanation}/ has "audience:" frontmatter
#        naming IDs the registry defines (README.md, index.md and the registry itself are exempt);
#     3. every embedded image or video in a Markdown file resolves to a file. One that is not under DIR
#        (default docs/media/generated) must be declared hand-made: put "hand-made: <reason>" on the same
#        line or the line before, as an HTML comment. Lines in code fences are skipped.
#   exit:  0 every check passed | 1 at least one FAILED | 2 no registry, so nothing was checked
# Not checked here:
#   - that a file under DIR was produced by the run that was meant to produce it, only that it exists there;
#   - that a screenshot still shows what the page says it shows;
#   - the C4 element column: nothing reads architecture/workspace.dsl for audience persons;
#   - that the registry itself is complete: only that the pages and scenarios agree with it;
#   - http(s) and data: media, which are counted and not fetched.
set -u
fail=0
ok() { echo "ok    [$1] $2"; }
bad() {
  echo "FAIL  [$1] $2"
  fail=1
}
note() { echo "note  $*"; }
TAB=$(printf '\t')

gen=docs/media/generated
while [ $# -gt 0 ]; do
  case "$1" in
    --generated)
      [ $# -ge 2 ] || {
        echo "usage: $0 [--generated DIR]" >&2
        exit 2
      }
      gen=${2%/}
      shift 2
      ;;
    *)
      echo "usage: $0 [--generated DIR]" >&2
      exit 2
      ;;
  esac
done

reg=docs/reference/audience-registry.md
[ -f "$reg" ] || {
  echo "FAIL  $reg not found: no registry, so nothing was checked" >&2
  exit 2
}

tmp=$(mktemp -d) || exit 1
[ -d "$tmp" ] || exit 1
trap 'rm -rf "$tmp"' EXIT

# ---------------------------------------------------------------- the registry: ID, category, derived cell
# Rows of the table under "## Audiences" only: the coverage matrix also starts a row with an ID.
awk -F'|' '
  /^## /{ in_a = ($0 ~ /^## +Audiences/); next }
  in_a && $2 ~ /^ *A[0-9]+ *$/ {
    id = $2; cat = $4; der = $6
    gsub(/ /, "", id); gsub(/[*]/, "", cat); gsub(/^ +| +$/, "", cat)
    print id "\t" cat "\t" der
  }' "$reg" >"$tmp/rows"
if [ ! -s "$tmp/rows" ]; then
  bad registry "$reg has no audience rows under '## Audiences' (| A1 | Role | Category | Needs | Derived Artifacts |)"
  exit 1
fi
cut -f1 "$tmp/rows" >"$tmp/ids"
n=$(wc -l <"$tmp/ids" | tr -d ' ')
dup=$(sort "$tmp/ids" | uniq -d | tr '\n' ' ')
if [ -n "$dup" ]; then bad registry "duplicate audience IDs: $dup"; else ok registry "$n audience IDs, none repeated"; fi
idlist=" $(tr '\n' ' ' <"$tmp/ids") "

# ---------------------------------------------------------------- docs: frontmatter audience
# prints "file<TAB>id" per ID, or "file<TAB>-" when the page has no usable audience line
page_audiences() {
  local f
  for f in "$@"; do
    awk -v F="$f" '
      NR == 1 { if ($0 == "---") fm = 1; else { print F "\t-"; done = 1 }; next }
      done { next }
      fm && $0 == "---" { if (!seen) print F "\t-"; done = 1; next }
      fm && /^audience:/ {
        v = $0; sub(/^audience:[ \t]*/, "", v); sub(/[ \t]*#.*$/, "", v); gsub(/[\[\]"\047,]/, " ", v)
        m = split(v, a, /[ \t]+/)
        for (i = 1; i <= m; i++) if (a[i] != "") { print F "\t" a[i]; seen = 1 }
        if (!seen) { print F "\t-"; seen = 1 }
      }
      END { if (!done && fm && !seen) print F "\t-" }
    ' "$f"
  done
}

: >"$tmp/doc-use" # "id<TAB>quadrant"
: >"$tmp/pages"
for d in tutorials howto how-to reference explanation; do
  [ -d "docs/$d" ] || continue
  find "docs/$d" -type f -name '*.md' ! -name README.md ! -name index.md ! -path "$reg" >>"$tmp/pages"
done
sort -o "$tmp/pages" "$tmp/pages"
if [ ! -s "$tmp/pages" ]; then
  note "no pages under docs/{tutorials,howto,how-to,reference,explanation}: nothing to trace on the docs side"
else
  pages=()
  while IFS= read -r l; do pages+=("$l"); done <"$tmp/pages"
  page_audiences "${pages[@]}" >"$tmp/pa"
  docbad=0
  while IFS="$TAB" read -r f id; do
    if [ "$id" = "-" ]; then
      bad docs "$f has no 'audience:' frontmatter naming a registry ID"
      docbad=1
    elif case "$idlist" in *" $id "*) false ;; *) true ;; esac then
      bad docs "$f names audience $id, which $reg does not define"
      docbad=1
    else
      q=${f#docs/}
      q=${q%%/*}
      [ "$q" = how-to ] && q=howto
      printf '%s\t%s\n' "$id" "$q" >>"$tmp/doc-use"
    fi
  done <"$tmp/pa"
  [ "$docbad" -eq 0 ] && ok docs "${#pages[@]} pages, each naming a registry ID"
fi

# ---------------------------------------------------------------- features: @audience tags
: >"$tmp/bdd-use"
bdd=0
find features -type f -name '*.feature' 2>/dev/null | sort >"$tmp/features"
if [ -s "$tmp/features" ]; then
  bdd=1
  feats=()
  while IFS= read -r l; do feats+=("$l"); done <"$tmp/features"
  awk -v ids="$idlist" '
    function addtags(line, scope,   m, a, i, id) {
      m = split(line, a, /[ \t]+/)
      for (i = 1; i <= m; i++) if (a[i] ~ /^@audience:/) {
        id = substr(a[i], 11)
        if (index(ids, " " id " ") == 0) printf "BADTAG\t%s:%d\t%s\n", FILENAME, FNR, id
        else { printf "USE\t%s\n", id; pend = pend " " id }
      }
    }
    FNR == 1 { feat = ""; rule = ""; pend = "" }
    /^[ \t]*@/ { addtags($0); next }
    /^[ \t]*Feature:/ { feat = pend; rule = ""; pend = ""; next }
    /^[ \t]*Rule:/ { rule = pend; pend = ""; next }
    /^[ \t]*Examples:/ { pend = ""; next }
    /^[ \t]*(Scenario Outline|Scenario Template|Scenario|Example):/ {
      if (pend == "" && rule == "" && feat == "") printf "UNTAGGED\t%s:%d\n", FILENAME, FNR
      if (pend != "") { m = split(pend, p, " "); for (i = 1; i <= m; i++) if (p[i] != "") printf "SCEN\t%s\n", p[i] }
      if (rule != "") { m = split(rule, p, " "); for (i = 1; i <= m; i++) if (p[i] != "") printf "SCEN\t%s\n", p[i] }
      else if (feat != "") { m = split(feat, p, " "); for (i = 1; i <= m; i++) if (p[i] != "") printf "SCEN\t%s\n", p[i] }
      pend = ""
    }
  ' "${feats[@]}" >"$tmp/bdd"
  nbad=0
  while IFS="$TAB" read -r kind a b; do
    case "$kind" in
      BADTAG)
        bad features "$a tags @audience:$b, which $reg does not define"
        nbad=1
        ;;
      UNTAGGED)
        bad features "$a is a scenario with no @audience:ID on it, its Rule or its Feature"
        nbad=1
        ;;
      SCEN) echo "$a" >>"$tmp/bdd-use" ;;
    esac
  done <"$tmp/bdd"
  [ "$nbad" -eq 0 ] && ok features "${#feats[@]} feature files, every scenario traced to a registry ID"
else
  note "no features/*.feature: scenario tracing skipped, and BDD coverage is not required of any audience"
fi

# ---------------------------------------------------------------- coverage: what each audience derives
: >"$tmp/cov"
while IFS="$TAB" read -r id cat der; do
  low=$(printf '%s' "$der" | tr '[:upper:]' '[:lower:]')
  need=""
  case "$low" in *bdd*) need="$need bdd" ;; esac
  case "$low" in *tutorial*) need="$need tutorials" ;; esac
  case "$low" in *how-to* | *howto*) need="$need howto" ;; esac
  case "$low" in *reference*) need="$need reference" ;; esac
  case "$low" in *explanation*) need="$need explanation" ;; esac
  if [ -z "$need" ]; then
    case "$cat" in
      Primary) need="bdd tutorials" ;;
      Integration) need="bdd reference" ;;
      Operational) need="bdd howto" ;;
      Contribution) need="explanation" ;;
    esac
  fi
  [ -n "$need" ] || printf 'NONE\t%s\t%s\n' "$id" "$cat" >>"$tmp/cov"
  for k in $need; do
    if [ "$k" = bdd ]; then
      [ "$bdd" -eq 1 ] || continue
      if grep -qx "$id" "$tmp/bdd-use"; then printf 'HAVE\t%s\t%s\n' "$id" "$k" >>"$tmp/cov"; else printf 'MISS\t%s\t%s\n' "$id" "$k" >>"$tmp/cov"; fi
    else
      if grep -q "^$id$TAB$k\$" "$tmp/doc-use"; then printf 'HAVE\t%s\t%s\n' "$id" "$k" >>"$tmp/cov"; else printf 'MISS\t%s\t%s\n' "$id" "$k" >>"$tmp/cov"; fi
    fi
  done
done <"$tmp/rows"
covbad=0
while IFS="$TAB" read -r kind id k; do
  case "$kind" in
    MISS)
      bad coverage "$id has no $k artifact tagged with its ID (its row names it, or its Category requires it)"
      covbad=1
      ;;
    NONE)
      bad coverage "$id: Category '$k' is none of Primary, Integration, Operational, Contribution, and its Derived Artifacts name no kind"
      covbad=1
      ;;
  esac
done <"$tmp/cov"
[ "$covbad" -eq 0 ] && ok coverage "every audience has the artifacts its row names ($(grep -c '^HAVE' "$tmp/cov") found)"

# ---------------------------------------------------------------- media: resolve, and generated or declared
# Inside a git repository, scan what git would track or add: ignored directories (deps/, _build/, target/ ...) hold
# other people's documentation. Outside one, skip the usual dependency and build directories by name.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git ls-files -co --exclude-standard -- '*.md' | while IFS= read -r f; do [ -f "$f" ] && printf '%s\n' "$f"; done | sort >"$tmp/mds"
else
  find . -type f -name '*.md' \
    ! -path '*/node_modules/*' ! -path './.git/*' ! -path '*/vendor/*' ! -path '*/deps/*' ! -path '*/_build/*' \
    ! -path '*/target/*' ! -path '*/.venv/*' ! -path '*/venv/*' ! -path '*/.tox/*' | sed 's|^\./||' | sort >"$tmp/mds"
fi
here=$(pwd -P)
nmedia=0
nremote=0
mbad=0
if [ -s "$tmp/mds" ]; then
  mdl=()
  while IFS= read -r l; do mdl+=("$l"); done <"$tmp/mds"
  awk '
    function emit(s, line) { printf "%s\t%d\t%d\t%s\n", FILENAME, FNR, marked, s }
    FNR == 1 { prev = ""; fence = 0 }
    /^[ \t]*(```|~~~)/ { fence = !fence; prev = $0; next }
    fence { prev = $0; next }
    {
      line = $0; marked = (line ~ /hand-made:/ || prev ~ /hand-made:/)
      rest = line
      while (match(rest, /!\[[^]]*\]\([^) \t]+/)) {
        s = substr(rest, RSTART, RLENGTH); sub(/^!\[[^]]*\]\(/, "", s); emit(s)
        rest = substr(rest, RSTART + RLENGTH)
      }
      rest = line
      while (match(rest, /<(img|video|source|audio)[^>]*>/)) {
        tag = substr(rest, RSTART, RLENGTH); rest = substr(rest, RSTART + RLENGTH)
        while (match(tag, /(src|poster)="[^"]+"/)) {
          s = substr(tag, RSTART, RLENGTH); sub(/^[a-z]+="/, "", s); sub(/"$/, "", s); emit(s)
          tag = substr(tag, RSTART + RLENGTH)
        }
      }
      prev = line
    }
  ' "${mdl[@]}" >"$tmp/media"
  while IFS="$TAB" read -r f ln marked ref; do
    case "$ref" in
      http://* | https://* | data:*)
        nremote=$((nremote + 1))
        continue
        ;;
    esac
    nmedia=$((nmedia + 1))
    p=${ref%%#*}
    p=${p%%\?*}
    case "$p" in /*) p=".$p" ;; *) p="$(dirname "$f")/$p" ;; esac
    if [ ! -f "$p" ]; then
      bad media "$f:$ln embeds $ref, which does not exist"
      mbad=1
      continue
    fi
    abs="$(cd "$(dirname "$p")" && pwd -P)/$(basename "$p")"
    rel=${abs#"$here"/}
    case "$rel" in
      "$gen"/*) ;; # generated: declared by where it lives
      *)
        if [ "$marked" -ne 1 ]; then
          bad media "$f:$ln embeds $rel: not under $gen/, and no 'hand-made: <reason>' on that line or the one before"
          mbad=1
        fi
        ;;
    esac
  done <"$tmp/media"
fi
if [ "$nmedia" -eq 0 ] && [ "$nremote" -eq 0 ]; then
  note "no embedded media found in any Markdown file"
else
  [ "$mbad" -eq 0 ] && ok media "$nmedia local media references resolve, each generated or declared hand-made"
  [ "$nremote" -gt 0 ] && note "$nremote remote media references (http, https, data) not fetched"
fi
note "a file under $gen/ is trusted to be generated, not proven to come from the current run"

exit "$fail"

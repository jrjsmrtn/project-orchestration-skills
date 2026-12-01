#!/usr/bin/env bash
# usage: audience.test.sh SCRIPT
# Plants one fault at a time in a throwaway repository and asserts check-audience-trace.sh reports it,
# after proving the clean fixture passes.
K=$1; fails=0
t(){ name=$1; want=$2; pat=$3; shift 3; out=$("$@" 2>&1); rc=$?; res=PASS; [ $rc -eq $want ] || res="BAD-RC($rc)"
  if [ "${pat:0:1}" = "!" ]; then echo "$out" | grep -qE "${pat:1}" && res="$res+UNEXPECTED-MATCH"; else echo "$out" | grep -qE "$pat" || res="$res+MISSING-MATCH"; fi
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails+1)); echo "$out" | grep -E '^(FAIL|note|ok)' | head -6 | sed 's/^/      /'; }; }
T=$(mktemp -d) || exit 1
[ -d "$T" ] || exit 1
cd "$T" || exit 1
build(){
  rm -rf ./* ./.[a-z]* 2>/dev/null
  mkdir -p docs/reference docs/tutorials docs/how-to docs/explanation features/user features/ops docs/media/generated
  cat > docs/reference/audience-registry.md <<'Y'
# Audience Registry

## Audiences

| ID | Audience | Category | Needs | Derived Artifacts |
|----|----------|----------|-------|-------------------|
| A1 | Reader | Primary | Use it | BDD:user-*, Tutorial:*, C4:Person |
| A2 | Operator | Operational | Run it | BDD:ops-*, Howto:* |
| A3 | Contributor | Contribution | Extend it | Explanation:* |

## Artifact Coverage Matrix

| Audience | BDD | Tutorial |
|----------|-----|----------|
| A9 | [ ] | [ ] |
Y
  printf -- '---\naudience: A1\ntitle: Start\n---\n# Start\n\n![shot](../media/generated/start.png)\n' > docs/tutorials/start.md
  printf -- '---\naudience: [A2]  # operators\n---\n# Deploy\n' > docs/how-to/deploy.md
  printf -- '---\naudience: "A3"\n---\n# Why\n' > docs/explanation/why.md
  printf -- '---\ntitle: Index page\n---\n# Reference index\n' > docs/reference/README.md
  printf 'png' > docs/media/generated/start.png
  printf '@audience:A1\nFeature: Use\n\n  Scenario: first\n    Given x\n\n  Scenario Outline: second\n    Given <a>\n    Examples:\n      | a |\n      | 1 |\n' > features/user/use.feature
  printf 'Feature: Ops\n\n  @audience:A2 @smoke\n  Scenario: deploy\n    Given y\n' > features/ops/deploy.feature
}
build
t "good fixture" 0 '!FAIL' $K
t "good: reports each check" 0 'ok    \[docs\].*ok    \[features\]|ok    \[features\]' $K
t "good: coverage counted" 0 'ok    \[coverage\]' $K
t "good: matrix row A9 is not an audience" 0 'ok    \[registry\] 3 audience IDs' $K
t "bad argument" 2 'usage' $K --nope
t "--generated needs a value" 2 'usage' $K --generated
rm docs/reference/audience-registry.md; t "no registry -> 2" 2 'no registry' $K; build
printf '# Audience Registry\n\n## Audiences\n\nnone yet\n' > docs/reference/audience-registry.md; t "registry with no rows" 1 'has no audience rows' $K; build
sed -i.b 's/^| A3 /| A1 /' docs/reference/audience-registry.md; t "duplicate registry ID" 1 'duplicate audience IDs: A1' $K; build
# --- check 2: docs
printf -- '---\ntitle: x\n---\n# x\n' > docs/tutorials/start.md; t "page with no audience line" 1 'docs/tutorials/start.md has no .audience:' $K; build
printf '# no frontmatter\n' > docs/tutorials/start.md; t "page with no frontmatter" 1 'docs/tutorials/start.md has no .audience:' $K; build
printf -- '---\naudience: A7\n---\n# x\n' > docs/tutorials/start.md; t "page names an unknown ID" 1 'names audience A7, which' $K; build
printf -- '---\naudience:\n---\n# x\n' > docs/tutorials/start.md; t "empty audience value" 1 'start.md has no .audience:' $K; build
printf -- '---\naudience: [A1, A9]\n---\n# x\n' > docs/tutorials/start.md; t "one good ID and one unknown" 1 'names audience A9' $K; build
printf -- '---\ntitle: x\n---\n' > docs/explanation/index.md; t "index.md is exempt" 0 '!index.md' $K; build
mkdir -p docs/howto; printf -- '---\naudience: A2\n---\n# d\n' > docs/howto/more.md; t "howto/ dir also read" 0 '!FAIL' $K; build
# --- check 1: scenarios
printf 'Feature: Use\n\n  Scenario: first\n    Given x\n' > features/user/use.feature; t "scenario with no tag anywhere" 1 'features/user/use.feature:3 is a scenario with no @audience' $K; build
printf '@audience:A8\nFeature: Use\n  Scenario: first\n    Given x\n' > features/user/use.feature; t "tag names an unknown ID" 1 'tags @audience:A8' $K; build
printf 'Feature: Use\n\n  Rule: r\n    @audience:A1\n    Scenario: first\n      Given x\n' > features/user/use.feature; t "scenario-level tag only" 0 '!FAIL \[features\]' $K; build
printf 'Feature: Use\n\n  @audience:A1\n  Rule: r\n    Scenario: first\n      Given x\n' > features/user/use.feature; t "rule-level tag covers its scenarios" 0 '!FAIL \[features\]' $K; build
printf 'Feature: Use\n\n  Scenario: tagged\n    Given x\n\n  @audience:A1\n  Scenario: later\n    Given x\n' > features/user/use.feature; t "a tag on a later scenario does not cover an earlier one" 1 'use.feature:3 is a scenario' $K; build
printf '@audience:A1\nFeature: Use\n  Scenario: a\n    Given x\n  Scenario: b\n    Given y\n    Examples:\n      | a |\n' > features/user/use.feature; t "Examples: is not a scenario" 0 '!FAIL \[features\]' $K; build
# --- coverage
rm features/ops/deploy.feature; t "audience with no scenario" 1 'A2 has no bdd artifact' $K; build
rm docs/how-to/deploy.md; t "audience with no how-to" 1 'A2 has no howto artifact' $K; build
rm docs/tutorials/start.md; t "audience with no tutorial" 1 'A1 has no tutorials artifact' $K; build
rm docs/explanation/why.md; t "audience with no explanation" 1 'A3 has no explanation artifact' $K; build
printf -- '---\naudience: A1\n---\n# Why\n' > docs/explanation/why.md; t "explanation tagged with another audience does not count" 1 'A3 has no explanation artifact' $K; build
sed -i.b 's/| Explanation:\* |/| - |/' docs/reference/audience-registry.md; rm docs/explanation/why.md; t "empty derived cell: falls back to the Category" 1 'A3 has no explanation artifact' $K; build
sed -i.b 's/, Tutorial:\*//' docs/reference/audience-registry.md; rm docs/tutorials/start.md; t "derived cell naming BDD only: no tutorial required" 0 '!FAIL' $K; build
sed -i.b 's/| Contribution |/| Wizard |/; s/| Explanation:\* |/| - |/' docs/reference/audience-registry.md; t "unknown Category and no derived kinds" 1 "Category 'Wizard'" $K; build
rm -rf features; t "no features dir: BDD not required, and says so" 0 'no features/\*.feature' $K; build
# --- check 3: media
rm docs/media/generated/start.png; t "embedded image missing" 1 'embeds ../media/generated/start.png, which does not exist' $K; build
mkdir -p docs/media; printf 'png' > docs/media/hand.png; printf -- '---\naudience: A1\n---\n# S\n\n![x](../media/hand.png)\n' > docs/tutorials/start.md
t "hand-made image without the marker" 1 'docs/media/hand.png: not under docs/media/generated/' $K
printf -- '---\naudience: A1\n---\n# S\n\n<!-- hand-made: the vendor logo -->\n![x](../media/hand.png)\n' > docs/tutorials/start.md; t "marker on the previous line" 0 '!FAIL' $K
printf -- '---\naudience: A1\n---\n# S\n\n![x](../media/hand.png) <!-- hand-made: a photo -->\n' > docs/tutorials/start.md; t "marker on the same line" 0 '!FAIL' $K
printf -- '---\naudience: A1\n---\n# S\n\n<!-- hand-made: a photo -->\n\n![x](../media/hand.png)\n' > docs/tutorials/start.md; t "marker two lines up does not count" 1 'not under docs/media/generated' $K
printf -- '---\naudience: A1\n---\n# S\n\n<img src="../media/generated/start.png" alt="x">\n<video poster="../media/generated/gone.png" src="../media/generated/start.png"></video>\n' > docs/tutorials/start.md; t "html poster attribute is checked too" 1 'gone.png, which does not exist' $K
printf -- '---\naudience: A1\n---\n# S\n\n![x](../media/generated/start.png?raw=1#top)\n' > docs/tutorials/start.md; t "query and fragment are stripped" 0 '!FAIL' $K
printf -- '---\naudience: A1\n---\n# S\n\n![x](/docs/media/generated/start.png)\n' > docs/tutorials/start.md; t "root-relative path" 0 '!FAIL' $K
printf -- '---\naudience: A1\n---\n# S\n\n![x](https://example.org/a.png)\n' > docs/tutorials/start.md; t "remote media counted, not fetched" 0 '1 remote media references' $K
printf -- '---\naudience: A1\n---\n# S\n\n```md\n![x](../nope.png)\n```\n' > docs/tutorials/start.md; t "image inside a code fence is skipped" 0 '!FAIL' $K
printf -- '---\naudience: A1\n---\n# S\n\n![x](../media/generated/../hand.png)\n' > docs/tutorials/start.md; t "a .. path out of the generated dir is not generated" 1 'docs/media/hand.png: not under' $K
build; mkdir -p shots; printf 'png' > shots/a.png; printf -- '---\naudience: A1\n---\n# S\n\n![x](../../shots/a.png)\n' > docs/tutorials/start.md
t "outside the generated dir by default" 1 'shots/a.png: not under' $K
t "--generated names another directory" 0 '!FAIL' $K --generated shots
build; printf '![x](docs/media/generated/start.png)\n![y](nope.png)\n' > README.md; t "a README outside docs/ is scanned" 1 'README.md:2 embeds nope.png' $K
# vendored and ignored directories are not the project's documentation
build; mkdir -p deps/lib _build/x target/y .venv/z; for d in deps/lib _build/x target/y .venv/z; do printf '![z](missing.png)\n' > $d/README.md; done
t "vendored dirs are skipped without git" 0 '!missing.png' $K
build; mkdir -p deps/lib; printf '![z](missing.png)\n' > deps/lib/README.md; printf 'deps/\n' > .gitignore; git init -q . 2>/dev/null
t "a git-ignored dir is skipped in a repository" 0 '!missing.png' $K
printf '![w](nope2.png)\n' > fresh.md
t "an untracked, not ignored page is still scanned" 1 'fresh.md:1 embeds nope2.png' $K
rm -rf .git
cd /; rm -rf "$T"
echo "failures: $fails"; exit $fails

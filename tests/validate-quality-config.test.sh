#!/usr/bin/env bash
# usage: validate-quality-config.test.sh SCRIPT
# Builds a throwaway project, plants one fault at a time, and asserts validate-quality-config.sh reports it
# with the right exit code. Each case starts from a project that passes.
K=$1; fails=0
t(){ name=$1; want=$2; pat=$3; shift 3; out=$("$@" 2>&1); rc=$?; res=PASS; [ $rc -eq $want ] || res="BAD-RC($rc)"
  if [ "${pat:0:1}" = "!" ]; then echo "$out" | grep -qE "${pat:1}" && res="$res+UNEXPECTED-MATCH"; else echo "$out" | grep -qE "$pat" || res="$res+MISSING-MATCH"; fi
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails+1)); echo "$out" | head -6 | sed 's/^/      /'; }; }
T=$(mktemp -d) || exit 1
[ -d "$T" ] || exit 1
cd "$T" || exit 1
# V: run the script, drop the colour codes (they sit between the mark and its text), keep its exit status
V(){ $K 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; return "${PIPESTATUS[0]}"; }
mk(){ rm -rf ./* ./.[a-z]* 2>/dev/null; mkdir -p docs/reference; : > docs/reference/quality-configuration.md; : > .editorconfig; : > .pre-commit-config.yaml; }
gomod(){ printf 'module x\n\ngo 1.22\n' > go.mod; }
wf(){ mkdir -p .github/workflows; printf '%s\n' "$1" > .github/workflows/ci.yml; }
stub(){ mkdir -p scripts; printf '#!/bin/sh\nexit %s\n' "$1" > scripts/check-tool-pins.sh; chmod +x scripts/check-tool-pins.sh; }

mk; t "good: a project with no go.mod passes" 0 'Validation PASSED' V
mk; gomod; t "good: a Go project with no workflows passes" 0 'Validation PASSED' V
mk; t "the report names every check that passed" 0 '✓ quality-configuration.md exists' V
mk; rm docs/reference/quality-configuration.md; t "no quality-configuration.md" 1 '✗ quality-configuration.md exists' V
mk; rm docs/reference/quality-configuration.md; t "a failure is followed by the summary" 1 'Errors: 1' V
mk; rm .editorconfig; t "no .editorconfig" 1 '✗ .editorconfig exists' V
mk; rm .pre-commit-config.yaml; t "no hook configuration at all" 1 '✗ a hook configuration exists' V
mk; rm .pre-commit-config.yaml; t "the line says which names are accepted" 1 'pre-commit-config.yaml or lefthook' V
mk; t "the passing line names the file it found" 0 '✓ a hook configuration exists \(.pre-commit-config.yaml\)' V
for n in lefthook.yml lefthook.yaml lefthook.json lefthook.toml .lefthook.yml .lefthook.yaml .lefthook.json .lefthook.toml .config/lefthook.yml; do
  mk; rm .pre-commit-config.yaml; mkdir -p "$(dirname "$n")"; : > "$n"; t "good: lefthook alone, as $n" 0 "✓ a hook configuration exists \\($n\\)" V
done
mk; rm .pre-commit-config.yaml; : > lefthook-local.yml; t "lefthook-local.yml alone is a personal override, not the project's" 1 '✗ a hook configuration exists' V
mk; : > lefthook.yml; t "both managers present is fine" 0 'Validation PASSED' V
mk; rm .pre-commit-config.yaml; : > lefthook.yml; rm .editorconfig; t "a lefthook project still fails a real fault" 1 '✗ .editorconfig exists' V
mk; rm .editorconfig .pre-commit-config.yaml; t "two missing files are both counted" 1 'Errors: 2' V
mk; gomod; wf '        go-version: x
        version: 1.22'; t "CI builds at the declared floor" 1 'CI builds at the declared floor \(1.22\)' V
mk; gomod; wf '        version: 1.25'; t "CI builds newer than the floor" 0 'Validation PASSED' V
mk; gomod; wf '        version: 1.220'; t "a longer version is not the floor" 0 '!declared floor' V
mk; gomod; wf '        version-file: go.mod
        version-file: go.mod'; t "two manifest call sites warn" 0 'Warnings: 1' V
mk; gomod; wf '        version-file: go.mod'; t "one manifest call site does not" 0 'Warnings: 0' V
mk; gomod; wf '        version-file: go.mod
        version-file: go.mod'; t "a warning leaves the exit code at 0" 0 'Validation PASSED' V
ec(){ printf '%b' "$1" > .editorconfig; }
mk; gomod; ec '[*]\nindent_style = space\n'; t "Go: [*] with spaces fails" 1 '✗ .editorconfig sets indent_style = space for \*\.go' V
mk; gomod; ec '[*]\nindent_style = space\n\n[*.go]\nindent_style = tab\n'; t "Go: a later [*.go] with tabs passes" 0 '✓ .editorconfig indents \*\.go with tabs' V
mk; gomod; ec '[*]\nindent_style = space\n\n[*.{ex,go}]\nindent_style = tab\n'; t "Go: tabs through a brace glob" 0 '✓ .editorconfig indents' V
mk; gomod; ec '[*]\nindent_style = tab\n'; t "Go: [*] with tabs passes" 0 '✓ .editorconfig indents' V
mk; gomod; ec '[*.go]\nindent_style = tab\n\n[*]\nindent_style = space\n'; t "Go: a later [*] with spaces wins over an earlier [*.go]" 1 'indent_style = space for' V
mk; gomod; ec '[*]\nindent_style = space\n\n[*.go]\nindent_style = tab\n\n[*.go]\nindent_style = space\n'; t "Go: the last matching section wins" 1 'indent_style = space for' V
mk; gomod; ec '[*]\nindent_style = space\n\n[*.{ex,go}]\nindent_style = tab\n\n[*.py]\nindent_style = space\n'; t "Go: a later section for another language does not count" 0 '✓ .editorconfig indents' V
mk; gomod; ec '[*]\r\nindent_style = space\r\n'; t "Go: CRLF line endings are read" 1 'indent_style = space for' V
mk; gomod; ec '# [*.go]\n[*.py]\nindent_style = space\n'; t "Go: another language's spaces are not flagged" 0 '!indent_style' V
mk; gomod; ec 'root = true\n[*]\nindent_size = 2\n'; t "Go: no indent_style at all is not flagged" 0 'Validation PASSED' V
mk; ec '[*]\nindent_style = space\n'; t "no go.mod: spaces are fine" 0 'Validation PASSED' V
mk; stub 0; t "tool pins check passes" 0 'Validation PASSED' V
mk; stub 1; t "tool pins check fails" 1 'Errors: 1' V
mk; stub 2; t "tool pins check finds nothing (exit 2) is an error" 1 'Errors: 1' V
mk; mkdir -p scripts; printf '#!/bin/sh\nexit 1\n' > scripts/check-tool-pins.sh; t "a tool pins script that is not executable is skipped" 0 'Validation PASSED' V
mk; rm .editorconfig; t "a failed run ends with Validation FAILED" 1 'Validation FAILED' V
mk; gomod; wf '        go-version: 1.22'; t "go-version at the floor is caught too" 1 'declared floor' V
mk; mkdir -p scripts; printf '#!/bin/sh\necho "$@" > "$(dirname "$0")/args"\n' > scripts/check-tool-pins.sh; chmod +x scripts/check-tool-pins.sh; V >/dev/null; t "tool pins is run on reuse and gitleaks" 0 '^reuse gitleaks$' cat scripts/args
echo "failures: $fails"; exit $((fails > 0))

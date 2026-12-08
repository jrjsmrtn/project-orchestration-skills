---
last-reviewed: 2026-12-07
sources:
  - https://go.dev/ref/mod
  - https://pkg.go.dev/golang.org/x/vuln/cmd/govulncheck
  - https://go.dev/doc/toolchain
---

# Go Quality Reference

Moved out of `SKILL.md` on 2026-12-07; the text is unchanged. The measurements in it were made with govulncheck v1.8.0 on go1.27.4, 2026-12-07.

## Toolchain floor and build version

The floor is the `go` directive in `go.mod`; the build version is `go-version:` in the workflow.

**Go's floor is easy to set by accident.** `go mod init` writes the whole version of the toolchain that ran
it as the `go` line (go1.27.4 wrote `go 1.27.4`), and that line is a requirement: an older `go` refuses the
module (`go.mod requires go >= 1.99.0`, measured on go1.27.4). The floor you get is one you did not choose. Set
it to the oldest version you test, with `go mod edit -go=1.26`, and let the floor job below prove it.

## Formatting and `.editorconfig`

`gofmt` is the formatter and indents with tabs. Add this to `.editorconfig`, after `[*]`:

```ini
# Go: gofmt indents with tabs and rewrites spaces, so an editor told to use spaces writes what the hook rejects.
# Keep this section after [*], which is where a later section overrides an earlier one. A Go project only.
[*.go]
indent_style = tab
```

## Dependency audit

Tool: `govulncheck ./...`, which checks the Go vulnerability database and exits **3** when it finds one. Install it with `go install golang.org/x/vuln/cmd/govulncheck@vX.Y.Z`.

For Go (measured with govulncheck v1.8.0 on go1.27.4, 2026-12-07, against a planted `golang.org/x/text@v0.3.6`):

- Scan the source and the artifact. `govulncheck ./...` and `govulncheck -mode=binary <binary>` both exit **3**
  on the planted dependency and **0** on a clean module.
- Exit 3 is a finding. Any other non-zero exit means it **could not run**: it exited 1 when the module needed a
  newer Go than the one running it. A gate that treats both alike reports a broken toolchain as a vulnerability,
  or the reverse. Test the exit code, and say which case it was.
- It takes `-tags`. A project that builds only with build tags passes the same tags, or the scan reads a
  different program from the one you ship.
- Install it at a pinned version, not `@latest`; "Go: pinning tools in `go.mod`" below is the alternative.

## Lockfile and frozen install

Commit `go.mod` and `go.sum`. `go build` and `go test` are read-only by default, and `go mod tidy -diff` fails on drift.

**Go.** A build does not edit `go.mod` unless told to. With an import missing from it, `go build` exits 1
(`no required module provides package`); with `GOFLAGS=-mod=mod` the same build succeeds and rewrites
`go.mod` (measured on go1.27.4), so `-mod=mod` in CI or a container is the unfrozen install. `go mod tidy -diff`
exits 1 when `go.mod` or `go.sum` would change and changes nothing itself, so a hook or CI step can fail on
drift. `go mod verify` checks the downloaded modules against the recorded hashes. A module that requires
nothing has no `go.sum`.

## Hook configuration

### lefthook

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    gofmt:
      glob: "*.go"
      run: |
        out="$(gofmt -l {staged_files})"
        if [ -n "$out" ]; then echo "gofmt needed for:"; echo "$out"; exit 1; fi
    go-vet:
      glob: "*.go"
      run: go vet ./...
    format-markdown:
      run: dprint check
      glob: "*.md"

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    test:
      run: go test ./...
    tidy:
      run: go mod tidy -diff
    vulncheck:
      run: govulncheck ./...
    hygiene:
      run: scripts/check-hygiene.sh
```

`dprint check` needs a `dprint.json`: without one it exits 11 ("No config file found"), so every commit that stages a `.md` file is blocked. If the project has none, create it before adding the hook (`echo '{}' > dprint.json && dprint config add markdown`), or drop the `format-markdown` command.

The core is `gofmt`, `go vet`, `go test`, `govulncheck` and `gitleaks`. A missing `govulncheck` is "command not found", a non-zero exit, so it fails
rather than skips; do not wrap it in the `command -v … || echo skipping` form. Run `govulncheck` in CI as well
(Step 9): the hook is bypassable, the CI job is not. `go mod tidy -diff` needs the module cache, so a first run
on a clean machine downloads.

**Linters beyond `go vet` are optional.** `staticcheck` and `golangci-lint` earn a gate only where every machine
and CI have them: an absent tool must fail the gate, so adding one to the hooks on a machine that lacks it
fails every push for a reason that has nothing to do with the code. Install it first, then add the gate.

**Go: pinning tools in `go.mod` (optional).** `go get -tool golang.org/x/vuln/cmd/govulncheck@vX.Y.Z` adds a
`tool` line to `go.mod`, and `go tool govulncheck ./...` then runs the version `go.mod` names, built by the
toolchain in use. That removes both "not installed" and a binary built with an older Go than the project. It
has a cost, measured on go1.27.4: in an empty module `go.mod` went from 3 to 14 lines (six indirect
requirements) and `go.sum` from none to 12 lines, then 22 after the `go mod tidy` that `go get -tool` leaves
needed (`go mod tidy -diff` exits 1 until then). The built binary gained no dependency, but `syft` on the source
tree lists the tool's modules as packages of the project.
Choose it knowingly; the install in CI above is the default.

**On a runner.** The lefthook configuration ran on `ubuntu-latest` on 2026-12-08 (lefthook 2.3.2, pre-commit 4.7.0, gitleaks 8.30.1, dprint 0.66.2), on a small project with go1.27.4: both stages passed on the clean tree, and a planted format fault failed the pre-commit stage, a failing test failed the pre-push stage and a staged fake token failed `gitleaks`. No fault was planted for `go vet`, `dprint check`, `go mod tidy -diff`, `govulncheck` or the hygiene script in this run.

### pre-commit framework

No pre-commit-framework configuration is provided for Go. Use lefthook.

## CI audit job

For Go, the job installs `govulncheck` at a pinned version and scans with the **build** toolchain, not the floor. It ran on `ubuntu-latest` on 2026-12-07 with go1.27.4: green on a module with no dependencies, and exit 3 (`GO-2021-0113`, in `golang.org/x/text` v0.3.0, reached by a call) with that module planted:

```yaml
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7
      - uses: actions/setup-go@<sha> # v7
        with: { go-version: "1.27" }   # the build line; never the floor
      - run: go install golang.org/x/vuln/cmd/govulncheck@v1.10.0
      - run: govulncheck ./...
```

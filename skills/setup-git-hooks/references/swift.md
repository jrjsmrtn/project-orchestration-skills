---
last-reviewed: 2026-12-22
sources:
  - https://www.swift.org/documentation/package-manager/
  - https://docs.swift.org/package-manager/
  - https://github.com/swiftlang/swift-package-manager
  - https://github.com/swiftlang/swift-format
  - https://github.com/nicklockwood/SwiftFormat
  - https://github.com/realm/SwiftLint
  - https://github.com/anchore/grype
---

# Swift Quality Reference

Written 2026-12-22 and measured that day on macOS (arm64), in scratch packages outside any repository, with Swift 6.4.4, `swift format` 6.4.4 (the toolchain's own), SwiftFormat 0.54.3, SwiftLint 0.63.2, grype 0.124.0, syft 1.36.0, lefthook 2.3.3 and prek 0.6.2. Nothing here ran on a CI runner or on Linux.

## Toolchain floor and build version

The floor is the `// swift-tools-version:` line at the top of `Package.swift`; the build version is the toolchain on the machine or runner.

**The floor is easy to set by accident.** `swift package init` wrote `// swift-tools-version: 6.4` with Swift 6.4.4 installed, so the floor you get is the toolchain you happened to have. A manifest that asks for more than the toolchain has is refused: `swift build` exited 1 with `package 'pkg' is using Swift tools version 99.0.0 but the installed version is 6.4.4`. Set the line to the oldest toolchain you test. Whether a given floor changes the language mode was not measured.

## Formatting and `.editorconfig`

Use **one** formatter. This reference uses `swift format`, the formatter that ships in the Swift toolchain, so there is nothing to install on a machine that can build the project. It indents with two spaces.

Measured, 2026-12-22, on a two-line function written once with two-space and once with four-space indentation:

| Formatter | two-space file | four-space file |
|---|---|---|
| `swift format lint --strict` | exit 0 | exit 1 |
| `swiftformat --lint` (SwiftFormat 0.54.3) | exit 1 | exit 0 |

The two reject each other's output, and rewriting one file with each produced different text (four spaces from SwiftFormat, two from `swift format`). Running both in the hooks fails every commit. **Neither reads `.editorconfig`**: the results above were identical with the file saying `indent_size = 2` and with it saying `4`. So the editor must be told what the formatter will write. Add this to `.editorconfig`, after `[*]`:

```ini
# Swift: `swift format` indents with two spaces and rewrites anything else, and does not read this file.
# Keep this section after [*], which is where a later section overrides an earlier one. A Swift project only.
[*.swift]
indent_style = space
indent_size = 2
```

**`swift format lint` exits 0 when it finds problems.** Only `--strict` makes findings exit 1 (11 lines of findings and exit 0 without it, exit 1 with it). A hook that omits `--strict` is green whatever the code looks like.

**SwiftLint is optional, and it disagrees with `swift format`.** On code that `swift format` had just written, SwiftLint exited 2 for three `identifier_name` findings (parameters `a` and `b`, and a constant `ok`; the first two were errors). Separately, `swift format` adds a trailing comma to a multi-line array and `swift format lint --strict` rejects one without it, while SwiftLint's `trailing_comma` rule warns about the comma it just wrote, so the two tools contradict each other there. Its exit codes: **2** on an error; on a file with only warnings, **0**, and **2** with `--strict`. If you add it, disable the rules that contradict `swift format` before you add the hook; which other rules conflict was not measured.

## Dependency audit

Tool: `grype dir:. --fail-on medium`, run in the package root. It reads `Package.resolved`, and exits **2** when it finds an advisory at or above the threshold.

Measured with grype 0.124.0 (database built 2026-12-22), against `swift-nio-http2` pinned at 1.27.0:

- It reports four advisories for that pin, all rated **Medium**, including `GHSA-qppj-fm5r-hxr3` (HTTP/2 rapid reset), which grype also marks as known-exploited. `--fail-on medium` exits 2. **`--fail-on high` exits 0**, so a gate set to High and Critical, as `setup-container-security` suggests for images, would not have stopped this pin.
- The same package at 1.47.0, resolved by `from: "1.45.0"`, gives no findings and exit 0, so the gate can pass.
- It needs only `Package.resolved`: a directory holding that file and `Package.swift` gave the same four rows, and syft listed the five pinned packages.
- **With no `Package.resolved` it finds nothing and exits 0**, even with the vulnerable pin declared in `Package.swift` (`No packages discovered`). A clean audit proves nothing until the lockfile is committed. The frozen build below fails without one, which is why it belongs in the same stage.
- A missing `grype` exits 127 in the hook and blocks the push.

`osv-scanner` was not installed here and was not tried.

## Lockfile and frozen install

Commit `Package.resolved`. `swift package init` does not ignore it (its generated `.gitignore` has no line for it).

A plain `swift build` repairs a stale lock: with the manifest asking for `1.28.0` and `Package.resolved` holding `1.27.0`, it exited 0 and rewrote the pin to 1.28.0. These all exited 1 on the same stale lock, said `an out-of-date resolved file was detected`, and left `Package.resolved` unchanged:

- `swift build --force-resolved-versions`
- `swift build --disable-automatic-resolution`
- `swift package resolve --force-resolved-versions`
- `swift package resolve --disable-automatic-resolution`

Both flags exited 0 on a current lock. With no `Package.resolved` at all they exit 1 (`a resolved file is required when automatic dependency resolution is disabled`) and create nothing. `swift test --disable-automatic-resolution` is accepted and passed. Use the frozen form in hooks and CI, so a lock that drifted fails instead of being rewritten.

## Hook configuration

### lefthook

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    swift-format:
      glob: "*.swift"
      run: swift format lint --strict {staged_files}

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    build:
      run: swift build --force-resolved-versions
    test:
      run: swift test --disable-automatic-resolution
    audit:
      run: grype dir:. --fail-on medium
```

Measured with lefthook 2.3.3 on a package that had been formatted with `swift format format -i`: a staged file with a format fault was refused at commit (exit 1), and so was a fabricated token (gitleaks, exit 1); a clean commit passed. At push, the vulnerable pin was refused by `audit` (exit 2) and the remote held no commits; with the pin fixed the push went through (`build`, `test` and `audit` passed), and with `grype` off `PATH` it was refused with exit 127 and the remote did not move.

`build` and `test` share `.build`, and with `parallel: true` SwiftPM printed `Another instance of SwiftPM is already running` and made the second one wait; both passed. Set `parallel: false` if that message is unwelcome. A first run on a clean machine resolves and compiles every dependency, which takes much longer than the 5 seconds measured on a warm `.build`.

The core is `swift format`, the frozen build and test, `grype` and `gitleaks`. A missing tool is "command not found", a non-zero exit, so it fails rather than skips; do not wrap it in the `command -v … || echo skipping` form.

### pre-commit framework

This block is also the configuration for prek, the preferred runner (see `python.md`, *prek*).

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.30.1
    hooks:
      - id: gitleaks

  - repo: local
    hooks:
      - id: swift-format
        name: swift format lint
        entry: swift format lint --strict
        language: system
        types: [swift]

      - id: swift-build
        name: swift build (frozen)
        entry: swift build --force-resolved-versions
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: swift-test
        name: swift test (frozen)
        entry: swift test --disable-automatic-resolution
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: grype
        name: grype (audit Package.resolved)
        entry: grype dir:. --fail-on medium
        language: system
        pass_filenames: false
        stages: [pre-push]
```

Measured with prek 0.6.2 in a fresh clone: `prek validate-config` passed; a staged format fault failed `swift format lint` and was refused; a clean commit passed it; the push ran gitleaks, build, test and grype and went through; with `grype` off `PATH` the push was refused (`Failed to run hook grype`) and the remote did not move.

**On a runner.** The hooks did not run on a runner; the CI job below did.

## CI audit job

The workflow ran on a GitHub-hosted `ubuntu-latest` runner on 2026-12-22, on **Linux only** (Swift 6.3.3, `x86_64-unknown-linux-gnu`; `macos-latest` was not tried). It was green on a clean project, and red at the `grype` step (exit 2, Medium advisories) with `swift-nio-http2` 1.27.0 pinned. `<sha>` is the commit of the tag in the comment, which `harden-github-actions` pins. Build in the `swift` container with the toolchain you build with, not the floor. **Audit on the plain runner:** the `swift` image has no `curl`, so installing `grype` inside it failed with exit 127 on the first try. The `grype` version and checksum below are `0.124.0` for Linux amd64, copied from its published `checksums.txt` and checked against the downloaded archive; change both together.

```yaml
  build:
    runs-on: ubuntu-latest
    container: swift:6.3   # the toolchain you build with
    steps:
      - uses: actions/checkout@<sha> # v7.0.1
      - run: swift build --force-resolved-versions
  audit:
    runs-on: ubuntu-latest   # not the swift container: it has no curl
    steps:
      - uses: actions/checkout@<sha> # v7.0.1
      - name: Install grype 0.124.0, pinned and checksum-verified
        run: |
          set -eu
          curl -sSfL -o /tmp/grype.tgz "https://github.com/anchore/grype/releases/download/v0.124.0/grype_0.124.0_linux_amd64.tar.gz"
          echo "eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe  /tmp/grype.tgz" | sha256sum -c -
          sudo tar -xzf /tmp/grype.tgz -C /usr/local/bin grype
      - run: grype dir:. --fail-on medium
```

The build job took 122 s and the audit job 88 s.

Keep the audit in CI as well as in the hooks: the hook is bypassable, the CI job is not.

---
last-reviewed: 2026-12-07
sources:
  - https://crates.io/crates/cargo-audit
  - https://rustsec.org/advisories/RUSTSEC-2020-0071
  - https://github.com/pre-commit/pre-commit-hooks
  - https://github.com/gitleaks/gitleaks
---

# Rust Quality Reference

Moved out of `SKILL.md` on 2026-12-07: the floor row, the audit row and the lockfile row are unchanged, and the Rust lines that sat in the Elixir + Rust-NIF lefthook block are reused in the standalone configuration below (that block stays in `SKILL.md`). Checked that day with cargo 1.100.0, clippy 0.1.100, rustfmt 1.11.0 and cargo-audit 0.22.1 (advisory database of 1627 advisories), lefthook 2.2.4 and pre-commit 4.7.0, in scratch crates outside any repository, with a negative control for each gate: unformatted code, a clippy warning, a missing and a stale `Cargo.lock`, a vulnerable pin, a `rust-version` newer than the toolchain. The older toolchain was rustc 1.80.1 installed through rustup into a throw-away `RUSTUP_HOME`. The lefthook file passed `lefthook validate` and both hook stages were run; the pre-commit file passed `validate-config` and both stages were run, and its `rev:` pins are the newest tags (`pre-commit-hooks` v6.0.0, `gitleaks` v8.30.1) with every hook id resolved at them. **Not run:** a Cargo workspace with several members, `cargo audit` on an unmaintained or yanked dependency (a warning, not a vulnerability), and the NIF layout with `root:`.

## Toolchain floor and build version

| Ecosystem | Floor | Build version |
|-----------|-------|---------------|
| Rust | `rust-version` (MSRV) in `Cargo.toml` | toolchain file / CI |

**A new crate has no floor.** `cargo new` (cargo 1.100.0, edition 2024) wrote no `rust-version`, so nothing refuses an older compiler until you set one. Once set, cargo enforces it: with `rust-version = "1.90"` and rustc 1.80.1, `cargo build` exits 101 (`rustc 1.80.1 is not supported by the following package: msrv@0.1.0 requires rustc 1.90`), and `cargo build --ignore-rust-version` builds anyway, so a gate must not pass that flag. Set the floor to the oldest compiler you test and let a CI job on that compiler prove it.

**The floor is not the audit tool's floor.** `cargo-audit` 0.23.0 declares `rust-version = 1.88`; `cargo install cargo-audit --version 0.23.0 --locked` on rustc 1.80.1 stops with `it requires rustc 1.88 or newer`. A crate whose floor is below that installs the audit tool with the build toolchain, never the floor. Pin the build toolchain in `rust-toolchain.toml` or in the workflow, and keep it apart from `rust-version`.

## Formatting and `.editorconfig`

`rustfmt` is the formatter and `cargo fmt -- --check` is the gate: it exits **0** on formatted code and **1** on code it would change, printing the diff (measured on both). `cargo fmt` indents with four spaces and rewrites tabs to spaces (a tab-indented file came out with four spaces). It does **not** read `.editorconfig`: with a `[*.rs]` section asking for tabs, a two-space indent and a 40-column line, `cargo fmt` still wrote four spaces and left the long lines. Its settings live in `rustfmt.toml`, not in `.editorconfig`.

So the shared `.editorconfig` template needs no Rust-specific line to agree with the formatter: `[*]` sets `indent_style = space`, and whatever width the editor picks, `cargo fmt` rewrites it to four. Add this only so an editor shows four columns while you type, after `[*]`:

```ini
# Rust: rustfmt indents with four spaces and ignores .editorconfig; this only keeps the editor in step.
[*.rs]
indent_size = 4
```

## Dependency audit

Tool: `cargo audit`, which checks `Cargo.lock` against the RustSec advisory database. Install it with `cargo install cargo-audit --version X.Y.Z --locked`; a missing binary is "no such command", a non-zero exit, so the gate fails rather than skips.

| Ecosystem | Tool | Checks | Prerequisite |
|-----------|------|--------|--------------|
| Rust | `cargo audit` | RustSec advisory DB | `cargo install cargo-audit` |

Measured with cargo-audit 0.22.1, against a crate pinned to `time = "=0.1.43"` (RUSTSEC-2020-0071):

- It exits **1** (`error: 1 vulnerability found!`) on that pin and **0** on a crate with no dependencies. The advisory database is fetched on every run, so the gate needs network.
- **A missing `Cargo.lock` is not an error for it.** Run in a crate with no lockfile it resolved one itself and audited that, exiting 1 on the same pin: it reports what a fresh resolve would install, not what you committed. The lockfile gate below is what makes the audit mean the committed tree.
- Exit 1 is a finding; exit 2 was an I/O failure (with no lockfile and a pin the registry had yanked, its own `cargo update` failed). Test the exit code, and say which case it was, as for the other ecosystems.

## Lockfile and frozen install

| Ecosystem | Lockfile (commit it) | Frozen/locked install (CI + containers) |
|-----------|----------------------|------------------------------------------|
| Rust | `Cargo.lock` | `cargo build --locked` |

`--locked` is a failure on drift, in both directions (cargo 1.100.0): with no `Cargo.lock`, `cargo build --locked` exits 101 (`cannot create the lock file … because --locked was passed to prevent this`); with a dependency added to `Cargo.toml` after the lock was written it exits 101 (`cannot update the lock file`). Both messages suggest `--offline` as the way to generate the lock, so do not copy that hint into a CI step. Put `--locked` on `cargo clippy` and `cargo test` as well, as the hooks below do, so every gate fails on drift rather than resolving anew.

## Hook configuration

For a crate at the repository root. In a multi-language repository, with the crate in a subdirectory, use the Rust lines of the Elixir + Rust-NIF block in `SKILL.md` ("Lefthook — Multi-Language Configuration"), which set `root:` to the crate.

### lefthook

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    format-rust:
      run: cargo fmt -- --check
      glob: "*.rs"

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    clippy:
      run: cargo clippy --all-targets --locked -- -D warnings
    test:
      run: cargo test --locked
    cargo-audit:
      run: cargo audit
```

`cargo clippy` is a rustup component: `cargo clippy` with the component absent is "no such command", a non-zero exit, so it fails rather than skips. With `-D warnings` a clippy lint exits **101** (`error: length comparison to zero`, measured); without it the same lint is a warning and the gate passes. `cargo fmt -- --check` ignores the file list lefthook could pass it: it checks the whole crate, so the `glob` only decides whether the gate runs. `cargo audit` takes the whole lockfile in the same way.

### pre-commit framework

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v6.0.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-toml
      - id: check-merge-conflict
      - id: detect-private-key

  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.30.1
    hooks:
      - id: gitleaks

  - repo: local
    hooks:
      - id: cargo-fmt
        name: cargo fmt
        entry: cargo fmt -- --check
        language: system
        files: \.rs$
        pass_filenames: false

      - id: cargo-clippy
        name: cargo clippy
        entry: cargo clippy --all-targets --locked -- -D warnings
        language: system
        files: \.rs$
        pass_filenames: false
        stages: [pre-push]

      - id: cargo-test
        name: cargo test
        entry: cargo test --locked
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: cargo-audit
        name: cargo audit
        entry: cargo audit
        language: system
        pass_filenames: false
        stages: [pre-push]
```

**Both configurations on a runner.** They ran on `ubuntu-latest` on 2026-12-08 (lefthook 2.3.2, pre-commit 4.7.0, gitleaks 8.30.1, dprint 0.66.2), on a small project with the stable toolchain and `cargo-audit` 0.23.0: both stages passed on the clean tree, and a planted format fault failed the pre-commit stage, a failing test failed the pre-push stage and a staged fake token failed `gitleaks`. No fault was planted for `cargo audit` in this run; `clippy` also rejected the planted failing test.

## CI audit job

The job installs `cargo-audit` at a pinned version and scans with the **build** toolchain, not the floor (`cargo-audit` 0.23.0 needs rustc 1.88, above many floors). The `rustup` lines assume a runner that ships `rustup`, as the GitHub-hosted Ubuntu images do; that ran on 2026-12-07 on `ubuntu-latest`. The job was green on a project with no dependencies and red (exit 1, `RUSTSEC-2021-0003` in `smallvec` 1.6.0) with that crate planted. `cargo install cargo-audit` compiles the tool from source, and the whole job took about 5 minutes there, against under a minute for the other ecosystems' audit jobs.

```yaml
# .github/workflows/ci.yml (excerpt)
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7
      - run: rustup toolchain install stable --profile minimal   # the build toolchain; never the floor
      - run: cargo install cargo-audit --version 0.23.0 --locked
      - run: cargo audit
```

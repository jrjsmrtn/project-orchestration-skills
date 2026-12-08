---
last-reviewed: 2026-12-07
sources:
  - https://hex.pm/docs/publish
  - https://hex.pm/packages/mix_audit
  - https://security.erlef.org/aegis/
---

# Elixir Quality Reference

Moved out of `SKILL.md` on 2026-12-07. Checked that day with Mix 1.20.2 on OTP 29: `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix deps.get --check-locked` and `mix help hex.audit` ran on a new project, and `mix credo`, `mix dialyzer` and `mix deps.audit` were confirmed to be absent until a dependency adds them. The `credo`, `dialyxir` and pre-commit configurations were run on a runner the next day (see Hook configuration). The `rev:` pins were moved to the current tags (`pre-commit-hooks` v6.0.0, `gitleaks` v8.30.1) after confirming every hook id they use exists at those tags.

## Toolchain floor and build version

The floor is the `elixir` requirement in `mix.exs`; the build version is the CI matrix.

## Formatting and `.editorconfig`

`mix format` is the formatter; the hook runs `mix format --check-formatted`. The shared `.editorconfig` template already sets two-space indents and a 120-column limit for `.ex` and `.exs`.

## Dependency audit

| Tool | Checks | Prerequisite |
|------|--------|--------------|
| `mix deps.audit` | Known **CVEs** in dependencies | add `{:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false}` to `mix.exs` |
| `mix hex.audit` | **Retired** Hex packages **and** packages with security advisories | built into Hex |

Run **both**: they read different advisory feeds, and each reports things the other does not.
Elixir/BEAM advisories are increasingly issued by the **Erlang Ecosystem Foundation**, now a CVE
Numbering Authority (CNA) for Hex.pm and the BEAM ecosystem under the **EEF Ægis** initiative, so
`mix deps.audit` is only as good as the advisory feed it consumes, which the EEF now curates.

## Lockfile and frozen install

Commit `mix.lock`. In CI, `mix deps.get --check-locked` fails when the lockfile would change.

## Hook configuration

`mix credo` and `mix dialyzer` are not part of Mix: add `{:credo, ...}` and `{:dialyxir, ...}` to `mix.exs` first, or the pre-push gates fail with "task could not be found".

### lefthook

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    format-elixir:
      run: mix format --check-formatted
      glob: "*.{ex,exs}"
    format-markdown:
      run: dprint check
      glob: "*.md"

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    compile:
      run: mix compile --warnings-as-errors
    credo:
      run: mix credo --strict
      glob: "*.{ex,exs}"
    test:
      run: mix test --exclude slow --exclude integration
    dialyzer:
      run: mix dialyzer
    deps-audit:
      run: mix deps.audit
    hex-audit:
      run: mix hex.audit
```

`dprint check` needs a `dprint.json`: without one it exits 11 ("No config file found"), so every commit that stages a `.md` file is blocked. If the project has none, create it before adding the hook (`echo '{}' > dprint.json && dprint config add markdown`), or drop the `format-markdown` command.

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
      - id: check-json
      - id: check-merge-conflict
      - id: detect-private-key

  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.30.1
    hooks:
      - id: gitleaks

  - repo: local
    hooks:
      - id: mix-format
        name: mix format
        entry: mix format --check-formatted
        language: system
        files: \.exs?$
        pass_filenames: false

      - id: mix-credo
        name: mix credo
        entry: mix credo --strict
        language: system
        files: \.exs?$
        pass_filenames: false
        stages: [pre-push]

      - id: mix-dialyzer
        name: mix dialyzer
        entry: mix dialyzer
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: mix-deps-audit
        name: mix deps.audit
        entry: mix deps.audit
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: mix-hex-audit
        name: mix hex.audit
        entry: mix hex.audit
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: mix-test-fast
        name: mix test (fast)
        entry: mix test --exclude slow --exclude integration
        language: system
        pass_filenames: false
        stages: [pre-push]
```

**Both configurations on a runner.** They ran on `ubuntu-latest` on 2026-12-08 (lefthook 2.3.2, pre-commit 4.7.0, gitleaks 8.30.1, dprint 0.66.2), on a small project with OTP 27 and Elixir 1.18, with `credo`, `dialyxir` and `mix_audit` as dependencies: both stages passed on the clean tree, and a planted format fault failed the pre-commit stage, a failing test failed the pre-push stage and a staged fake token failed `gitleaks`. No fault was planted for compile warnings, `credo`, `dialyzer`, `deps.audit`, `hex.audit` or `dprint check` in this run.

## CI audit job

The job ran on `ubuntu-latest` on 2026-12-07 with OTP 27 and Elixir 1.18: green on a project whose only dependency is `mix_audit`, and red at `mix deps.audit` (exit 1) with `plug` 1.14.0 planted. `mix deps.get` printed the advisories for that version too, and exited 0, so the audit step is what fails the job.

```yaml
# .github/workflows/ci.yml (excerpt)
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7
      - uses: erlef/setup-beam@<sha> # v1
        with: { otp-version: "27", elixir-version: "1.18" }
      - run: mix deps.get
      - run: mix deps.audit   # known CVEs (needs :mix_audit)
      - run: mix hex.audit    # retired packages
```

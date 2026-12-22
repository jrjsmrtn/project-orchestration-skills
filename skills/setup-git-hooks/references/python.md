---
last-reviewed: 2026-12-22
sources:
  - https://docs.astral.sh/uv/concepts/projects/sync/
  - https://docs.astral.sh/ruff/formatter/
  - https://pypi.org/project/pip-audit/
  - https://github.com/pypa/pip-audit
  - https://github.com/astral-sh/ruff-pre-commit
  - https://github.com/pre-commit/pre-commit-hooks
  - https://github.com/gitleaks/gitleaks
  - https://github.com/j178/prek
  - https://prek.j178.dev/
---

# Python Quality Reference

Moved out of `SKILL.md` on 2026-12-07; the text is moved as it was, except where a line says it was corrected. Measured that day, in scratch projects outside any repository, with uv 0.13.0, ruff 0.17.0, pip-audit 2.10.1, lefthook 2.2.4, pre-commit 4.6.2 and CPython 3.14.10 (3.13.18 for the floor check). Run: the exit codes of `ruff format --check` and `ruff check`; `uv lock --check`, `uv sync --locked` and `uv sync --frozen` on a current and on a stale lock; `pip-audit` on a vulnerable and a clean pin, by requirements file, by project path and bare; `lefthook validate` and a `lefthook run pre-commit` on the YAML below; `pre-commit validate-config` and `pre-commit run` (both stages) on the YAML below, with `gitleaks` skipped. Each check was also fed a bad input and failed as it should. **Not run** that day (the `gitleaks` hook, `dprint` and the GitHub Actions job have run on a runner since): `mypy` and `pytest` on a real codebase, and `pip-audit --fix`. Vulnerability counts in this file move daily; the exit codes do not.

## Toolchain floor and build version

The floor is `requires-python` in `pyproject.toml`; the build version is `python-version:` in CI.

**uv sets the floor from the interpreter it ran with, as `go mod init` does.** `uv init` on a machine whose Python was 3.14 wrote `requires-python = ">=3.14"` and a `.python-version` of `3.14`; `uv sync --python 3.13` then refused (`incompatible with the project's Python requirement: >=3.14`, exit 2). Set the floor to the oldest version you test, and run `uv lock` after changing it, since `uv.lock` records `requires-python` too.

## Formatting and `.editorconfig`

`ruff format` is the formatter and `ruff check` the linter. Both exit **1** when there is something to report (`ruff format --check .` on `x=1` exits 1 and changes nothing; `ruff check .` on an unused import exits 1) and **0** on clean code.

Add this to `.editorconfig`, after `[*]`:

```ini
[*.py]
indent_size = 4

[*.{ex,exs,py,js,ts}]
max_line_length = 120
```

The second section is shared with the other languages in the template, which is why `py` is in its list.

## Dependency audit

Tool: `pip-audit`, which checks known CVEs (PyPI / OSV). Install it with `pip install pip-audit` (or `uv`).

**Corrected, and measured with pip-audit 2.10.1:**

- **The default source is PyPI's vulnerability data, not OSV.** `-s pypi` is the default; `-s osv` is the opt-in. Both exit 1 on `requests==2.19.0` (10 findings reported).
- **A bare `pip-audit` audits the environment of the Python it is installed in, not the project.** Installed through pipx, it audited its own environment (44 findings in 4 packages) in a project whose only dependency was one pin, and with a project virtualenv active it printed a warning saying the project environment would not be audited. The hook therefore runs `pip-audit .`, which resolves the project's own dependencies from `pyproject.toml`: it reported the planted `requests==2.19.0` and exited 1, and exited 0 on a clean pin.
- **A requirements file is the lock-faithful alternative.** `uv export --locked --no-emit-project --no-hashes | pip-audit -r /dev/stdin --no-deps --disable-pip` audits exactly what `uv.lock` pins, exits 1 on the planted pin and 0 on a clean one, and `uv export --locked` itself exits 1 when the lock is stale. Keep `set -o pipefail` in a script that uses it, or a failing export is hidden behind `pip-audit` on empty input.
- **`--locked` does not read `uv.lock`.** `pip-audit --locked .` in a uv project exited 1 with `no lockfiles found`; it accepts `pylock.toml`. It needs a project path, and without one it exits 2.
- **Exit 1 is a finding and also an error.** `no lockfiles found` and a real finding both exit 1; only the output tells them apart. A gate that must distinguish them reads the output, or runs `-f json` and parses it.
- `uv audit` exists in uv 0.13.0 and queries OSV, but it prints that it is experimental and may change; it exited 1 on the planted pin and 0 on a clean project. Prefer `pip-audit` until that warning goes.

## Lockfile and frozen install

| Ecosystem | Lockfile (commit it) | Frozen/locked install (CI + containers) |
|-----------|----------------------|------------------------------------------|
| Python (uv) | `uv.lock` | `uv sync --locked` (`--frozen` passes only beside a lock check: see below) |

**Corrected: `--frozen` does not fail on a stale lock, `--locked` does.** With `requests==2.19.0` added to `pyproject.toml` and the lock not regenerated (uv 0.13.0):

| Command | Exit | What it did |
|---------|------|-------------|
| `uv lock --check` | 1 | reported the lock out of date, changed nothing |
| `uv sync --locked` | 1 | `The lockfile at uv.lock needs to be updated, but --locked was provided` |
| `uv sync --frozen` | **0** | installed the old lock as it stood; `requests` was **not** installed |

`--frozen` is the deterministic install (it fails only when `uv.lock` is missing: exit 1), but it is not a drift check. Use `uv sync --locked` in CI and containers, or add `uv lock --check` beside `--frozen`. All three exit 0 on a current lock.

`check-hygiene.sh` asserts this: `uv sync --frozen` fails unless a CI file or Containerfile also checks the lock. `--frozen` stays valid for an early container layer, where uv cannot check the lock before the project's `pyproject.toml` files are copied ([uv's Docker guide](https://docs.astral.sh/uv/guides/integration/docker/) uses it there).

## Hook configuration

`mypy` and `pytest` are not part of the toolchain this file installs: add them to the project's dev dependencies first. `pytest` exits **5** when it collects no tests (measured), so the pre-push gate fails on a project that has none yet.

### lefthook

Corrected: `pip-audit` became `pip-audit .` (see the audit section). `lefthook validate` accepts this file (`All good`) and exits 1 on a broken one; a `lefthook run pre-commit` on a staged `x=1` ran both ruff commands and failed on `ruff format --check`.

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    ruff-format:
      run: ruff format --check .
      glob: "*.py"
    ruff-check:
      run: ruff check .
      glob: "*.py"
    format-markdown:
      run: dprint check
      glob: "*.md"

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    mypy:
      run: mypy .
    pip-audit:
      run: pip-audit .
    test:
      run: pytest -m "not slow and not integration"
```

`dprint check` needs a `dprint.json`: without one it exits 11 ("No config file found"), so every commit that stages a `.md` file is blocked. If the project has none, create it before adding the hook (`echo '{}' > dprint.json && dprint config add markdown`), or drop the `format-markdown` command.

### pre-commit framework

This block is the configuration for **prek** as well: see *prek* below, which is the preferred runner for a Python project.

Corrected: the ruff pin was `v0.1.9`; it is now `v0.17.6`, the current tag, and the hook id `ruff` (kept upstream only as a "legacy alias") is `ruff-check`. `pip-audit` became `pip-audit .`. The other two `rev:` values were already current: `pre-commit-hooks` v6.0.0 and `gitleaks` v8.30.1 are the newest tags (`git ls-remote`, 2026-12-07), and every hook id below exists at its tag. `pre-commit validate-config` accepts the file and rejects a malformed one. `pre-commit run --all-files` failed `ruff format` on `x=1` (it also rewrites the file, so the commit stops once and passes on the second try) and passed on `x = 1`; `--hook-stage pre-push` failed `pip-audit` on a planted pin.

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

  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.17.6
    hooks:
      - id: ruff-check
        args: [--fix]
      - id: ruff-format

  - repo: local
    hooks:
      - id: mypy
        name: mypy
        entry: mypy .
        language: system
        types: [python]
        pass_filenames: false
        stages: [pre-push]

      - id: pip-audit
        name: pip-audit
        entry: pip-audit .
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: pytest-fast
        name: pytest (fast)
        entry: pytest -m "not slow and not integration"
        language: system
        pass_filenames: false
        stages: [pre-push]
```

**Both configurations on a runner.** They ran on `ubuntu-latest` on 2026-12-08 (lefthook 2.3.2, pre-commit 4.7.0, gitleaks 8.30.1, dprint 0.66.2), on a small project with Python 3.14: both stages passed on the clean tree, and a planted format fault failed the pre-commit stage, a failing test failed the pre-push stage and a staged fake token failed `gitleaks`. No fault was planted for `ruff check`, `mypy`, `pip-audit` or `dprint check` in this run.

### prek

prek runs the `.pre-commit-config.yaml` block above unchanged. Measured on 2026-12-22 in a scratch Python
project outside any repository, with the block taken from this file and **prek 0.5.10** (the MacPorts port)
and **prek 0.6.2** (PyPI, released 2026-12-21, MIT), against `pre-commit` 4.7.0 for the comparisons.

| Case | Result |
|---|---|
| `prek validate-config` on the Elixir, Node, Python and Rust blocks of these references | exit 0 for all four, in both prek versions. Go has no block. A config with `repos: not-a-list`, and one with an unknown `language:`, exit 1, so the check can fail |
| clean tree, commit stage | all hooks pass |
| planted format fault, staged | `ruff format` fails with "files were modified", exit 1, and no commit is made; `pre-commit` gives the same |
| fabricated token, staged | `gitleaks` fails, exit 1; `pre-commit` gives the same |
| push with a failing test, `stages: [pre-push]` installed | the push is refused (0.5.10 and 0.6.2); under 0.5.10 the bare remote was checked and held the same commits as before |
| a `language: system` hook whose tool is off `PATH` (`mypy`) | prek exits **2** with `Failed to run hook` and the push is refused; `pre-commit` exits 1 with the hook `Failed`. **Neither passes silently**, which is the rule `SKILL.md` sets for a gate whose tool is missing |
| `core.hooksPath` set, then install | `pre-commit install` (4.6.2) refuses (`Cowardly refusing to install hooks with core.hooksPath set`, exit 1). prek 0.5.10 installs into that path. prek 0.6.2 registers the hooks in git config instead, and they fired under both Apple git 2.54.0 and MacPorts git 2.56.1, with and without `core.hooksPath` |
| a fresh `PREK_HOME`, with neither `uv` nor `pre-commit` on `PATH` | `prek run --all-files` passed 8 hooks and the cache came to 96 MB |

**Differences to know about.**

- Install the stages you use with `prek install -t pre-commit -t pre-push`. 0.5.10 also honoured
  `default_install_hook_types` in the config; with 0.6.2 that was not exercised, because its registration is not a file in `.git/hooks`.
- `SKIP=hook-id` in the environment works in both runners. `--skip` and `--stage` are prek flags; `pre-commit`
  spells the stage `--hook-stage` and has no `--skip`.
- `prek update --freeze --dry-run` lists each repository's new revision as a commit SHA, with the tag kept as a
  `# frozen:` comment, and writes nothing. It also moves the pin: `ruff-pre-commit` went from `v0.17.6` to `v0.17.8`.
  Whether to freeze is the project's decision; the block above keeps tags.

**Not measured:** git older than 2.54 with prek 0.6.2, whose config-based
registration its README ties to 2.54 or later, so after installing on an older git, plant a fault and confirm the hook fires;
prek's own `prek.toml` and `[tool.prek]` formats; workspace mode; Windows; and the pre-push file set.

**On a runner.** `pip-audit` aborted as a prek hook in the local scratch environment, where it was skipped with `SKIP`; it passed in the pre-push stage on the runner below. The job ran on a GitHub-hosted `ubuntu-latest` runner on 2026-12-22 with prek 0.6.2: green on a clean project (67 s), red at the commit stage with an unformatted file (`ruff-format` modified it, exit 1), and red at the pre-push stage with a failing test (pytest, exit 1). The hooks that run from the project's environment need `.venv/bin` on `PATH` for the pre-push step. `<sha>` is the commit of the tag in the comment, which `harden-github-actions` pins.

```yaml
  hooks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7.0.1
      - uses: astral-sh/setup-uv@<sha> # v10.4.2
      - run: uv tool install prek==0.6.2
      - run: uv sync --locked
      - run: prek run --all-files
      - run: PATH="$PWD/.venv/bin:$PATH" prek run --stage pre-push --all-files
```

## CI audit job

The job audits what `uv.lock` pins, with the **build** Python, not the floor. Its commands were run locally (lock check, export, `pip-audit`: exit 1 on a planted `requests==2.19.0`, 0 on a clean project), and the workflow ran on a GitHub-hosted `ubuntu-latest` runner on 2026-12-07: green on a clean project, and red at the `pip-audit` step (37 known vulnerabilities in 3 packages) with `requests==2.19.0` planted. `<sha>` is the commit of the tag in the comment, which `harden-github-actions` pins. `astral-sh/setup-uv` publishes no floating `v10` tag, only `v10.x.y`, so the comment names the full version.

```yaml
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7
      - uses: actions/setup-python@<sha> # v7
        with: { python-version: "3.14" }   # the build line; never the floor
      - uses: astral-sh/setup-uv@<sha> # v10.4.2
      - run: uv lock --check
      - run: pip install pip-audit==2.10.1
      - run: |
          set -o pipefail
          uv export --locked --no-emit-project --no-hashes \
            | pip-audit -r /dev/stdin --no-deps --disable-pip
```

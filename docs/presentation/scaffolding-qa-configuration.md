---
marp: true
theme: throughline-dark
paginate: true
footer: © 2026 Georges Martin — AI-Assisted Project Orchestration
style: |
  .small { font-size: 0.75rem; }
  .pele { --pele-bg: var(--tl-canvas, #161616); --pele-fg: var(--tl-text, #f4f4f4); --pele-muted: var(--tl-text-muted, #c6c6c6); --pele-line: var(--tl-border, #6f6f6f); --pele-surface: var(--tl-surface, #262626); --pele-surface-alt: var(--tl-surface-raised, #393939); --pele-border: var(--tl-border, #6f6f6f); --pele-accent: var(--tl-accent, #4589ff); }
  .pele svg { width: 100%; max-height: 380px; }
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "" -->

# Scaffolding a project's QA configuration

Two skills, one source of truth, and checks that can fail

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## What you ask your agent

> Set up quality gates for this project. It is a Python command-line tool.

The `setup-git-hooks` skill is the agent's instructions. It runs after `bootstrap-project` and `setup-adrs`, or on an existing project that has no gates.

It needs three things from you:

- the technology stack
- your quality tool preferences, or the defaults for that ecosystem
- a multi-remote strategy, if you push to a private and a public remote

---

## Two stages: fast on commit, thorough on push

| Stage | Budget | Runs |
|---|---|---|
| **Pre-commit** | under 30 seconds | file hygiene, secret detection, formatting |
| **Pre-push** | under 3 minutes | strict linting, type checking, dependency audit, fast tests |

Slow checks wait for the push, so a commit never feels expensive.

---

## One reference document comes first

Before any tool is configured, the skill writes `docs/reference/quality-configuration.md`.

It is the single source of truth for:

- **toolchain versions**: floor, build and inherited
- **formatting standards**: indent, line length, line endings
- **which check runs at which stage**: pre-commit, pre-push or CI

Every other config is written to match it.

---

## The consistency chain

```mermaid
flowchart LR
  ref["quality-configuration.md<br/>single source of truth"] --> editor[".editorconfig"]
  editor --> linters["linter configs"]
  linters --> hooks["hook config<br/>lefthook or pre-commit"]
  hooks --> ci["CI workflow"]
```

Each link must match the one above. `validate-quality-config` checks it.

---

## What the skill creates

- `docs/reference/quality-configuration.md`
- `.editorconfig`
- `.lefthook.yml` or `.pre-commit-config.yaml`, and the installed `pre-commit` and `pre-push` hooks
- `.gitleaks.toml` and `.gitleaksignore`, if the project needs allowlists
- `scripts/need.sh`, so a missing tool fails the gate
- a CI `audit` job for dependencies, with a scheduled re-run

---

## Secret detection in three layers

1. **A global gitleaks config**, for infrastructure-specific patterns and your own allowlists.
2. **A project config**, for test fixtures, documentation examples and stop words such as `test`, `example` and `fake`.
3. **The pre-commit hook**, which runs `gitleaks protect --staged` on every commit.

The hook stops a secret before it enters history.

---

<!-- _class: invert -->

## A gate that cannot run must fail, not skip.

---

## Why a skipped gate is dangerous

The natural template is:

```bash
if command -v luacheck >/dev/null; then luacheck .; else echo "luacheck not installed — skipping"; fi
```

It exits 0, and lefthook shows exit 0 as a green tick, the same as a clean run.

Measured on lefthook 2.2.2 with the tool off `PATH`: the skipping gate printed a green tick and the push went ahead. The failing gate printed `luacheck not found` and lefthook exited 1.

---

## Hooks can be bypassed, so CI repeats the audit

`git push --no-verify` skips a pre-push hook.

For real enforcement the skill adds a dependency audit as a **CI job**, which a push cannot skip. It also runs on a schedule, so newly disclosed advisories are caught on branches that see no commits.

---

## Floor is not build

| Role | Meaning |
|---|---|
| **Floor** | the oldest a consumer needs: a compatibility claim |
| **Build** | what CI and releases are actually built with |
| **Inherited** | a floor a dependency forces on you |

Build with the current version, never the floor. Prove the floor in one separate CI job.

`validate-quality-config` checks that the two are deliberately different.

---

## Each stack's facts live in one file

Go, Elixir, Rust, Python and Node each have a reference file in the skill. It holds what is true of that stack and nothing else:

- the toolchain floor and the build version
- formatting and `.editorconfig`
- the dependency audit tool and how to read its exit code
- the lockfile and the frozen install
- the hook configuration, and the CI `audit` job

**What you ask:** name your stack. The agent reads that stack's file.

**For any other stack** there is no file, only the principles. Check the commands the agent picks.

**How you know it is current:** each file carries a `last-reviewed` date, and a gate in the plugin repository fails a file older than 182 days.

---

## The second skill: validate-quality-config

It checks the chain from the reference document down to CI, and one more property:

**every lint, format and compliance tool is pinned to one exact version, identical in the hooks, the `justfile` and CI.**

```text
scripts/check-tool-pins.sh TOOL [TOOL...]
exit 0: all pins exact and identical
exit 1: floating or differing pins
exit 2: no pin found for a tool
```

Exit 2 is a failure. A checker that found nothing has checked nothing.

---

## A second check: hygiene

`scripts/check-hygiene.sh` tests, from the repository root:

- `.gitignore` covers `.env`, `*.pem`, `*.key`, `credentials.json` and `CLAUDE.local.md`, and does not ignore `.env.example`
- each manifest has a lockfile that is **committed**, not just on disk
- CI and container installs are frozen: `npm ci`, `uv sync --locked`, `cargo build --locked`

Exit 0 means all passed. Exit 1 means at least one failed.

---

## Verify it yourself

```bash
ls -la .git/hooks/pre-commit .git/hooks/pre-push
lefthook run pre-commit
lefthook run pre-push
scripts/check-hygiene.sh; echo "exit=$?"
```

A gate you have never seen fail is unproven. Remove its tool and confirm the exit code is non-zero.

<span class="small">Or ask your agent to run them, and read the exit codes yourself.</span>

---

## Takeaways

- **One reference document**, and every config matches it.
- **Two stages**: fast on commit, thorough on push, and the audit again in CI.
- **A gate that cannot run fails.** A green tick must mean a scan ran.
- **Two checks, with exit codes**: tool pins and hygiene.

<span class="small">Source: the `setup-git-hooks` and `validate-quality-config` skills in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

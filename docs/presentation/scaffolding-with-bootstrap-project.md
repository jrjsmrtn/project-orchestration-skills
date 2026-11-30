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

# Scaffolding a project with bootstrap-project

What you ask, what the agent writes, how you check it

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## You ask your agent; the skill is its instructions

`bootstrap-project` is a set of instructions your coding agent follows. You say what you want, the way you would to a colleague:

> Bootstrap this new project at tier t0. It is a small command-line tool called hello that prints a greeting. Public or private is not decided yet.

You name the tier, say what the project is, and say what you have **not** decided.

---

## What the agent needs to know

- **Name** and a one-to-two sentence **description**
- **Tier**: t0, t1 or t2
- **Category**: development, infrastructure or hybrid
- **Type** and **stack**
- **Licence**, required from t1
- **Git remotes**
- **Distribution profile**: Private (the default) or Public

---

## The loop

```mermaid
flowchart LR
  you["You<br/>tier and project facts"] --> agent["Agent loads<br/>bootstrap-project"]
  agent --> files["Writes the artifacts<br/>for that tier"]
  files --> check["Runs<br/>check-bootstrap.sh"]
  check --> verify["You run it too<br/>and read the exit code"]
```

The agent's report is a claim. The exit code is the evidence.

---

## The tier decides what gets scaffolded

| Tier | Artifacts |
|---|---|
| **t0** | `.gitignore`, `CLAUDE.md`, git on `main`, first conventional commit |
| **t1** | + `CHANGELOG.md`, `develop` branch, `README.md`, ADRs, git hooks |
| **t2** | + `docs/` tree, roadmap, architecture model, Sprint 1 plan |

Each tier contains the one below.

---

## t0: the smallest set that keeps the reasoning

- `.gitignore`, with technology-specific and security patterns
- `CLAUDE.md`, with `Current tier: **t0**`
- git initialised on `main`
- one first conventional commit

No `docs/` tree, no ADRs, no changelog. Those come with promotion.

---

## t1 adds decisions and gates

- `CHANGELOG.md` with an `[Unreleased]` section
- a `develop` branch, created from `main`
- a `README.md` skeleton
- ADR-0001 to 0003, written through `setup-adrs`
- pre-commit and pre-push hooks, set up through `setup-git-hooks`

---

## t2 adds structure and cadence

- the `docs/` tree: tutorials, howto, reference, explanation, adr, architecture, sprints, roadmap
- `docs/roadmap/roadmap.md` with the initial phases
- `architecture/workspace.dsl`, through `setup-architecture-as-code`
- `docs/sprints/sprint-0001-plan.md`, through `plan-sprint`
- a `## Current Development Status` section in `CLAUDE.md`

---

## Bootstrapping an existing project

- **Start at t0 straight away**, then promote.
- **Rationale comes from `CLAUDE.md` and the commit history.** The skill says not to invent it.
- **Going to t2 moves existing docs into the four quadrants.** It does not duplicate them.
- **No retroactive sprints.** Work already done goes in the roadmap and changelog.

---

## A worked example: one real run at t0

One headless run, on 2026-11-17, in an empty git repository:

- wrote two files, `.gitignore` and `CLAUDE.md`
- made one commit, `chore: bootstrap project at tier t0`
- ran `check-bootstrap.sh` and reported that it passed
- asked nothing, and chose nothing the user had not decided

Stack and licence were recorded as "not chosen yet". The profile was Private, the skill's default.

---

## Do not take "it passed" on trust

```bash
scripts/check-bootstrap.sh
echo "exit=$?"
```

```text
ok    [t0] at least one conventional commit
ok    [t0] CLAUDE.md states 'Current tier: **t0**'
ok    [t0] .gitignore covers .env, *.pem, *.key, credentials.json, CLAUDE.local.md
exit=0
```

Exit **0**: every check passed. **1**: a check failed. **2**: the tier could not be determined.

---

## A check that has only passed is unproven

Remove one line from `.gitignore`, and run the check again:

```text
ok    [t0] at least one conventional commit
ok    [t0] CLAUDE.md states 'Current tier: **t0**'
FAIL  [t0] .gitignore does not ignore: .env
exit=1
```

It names what you removed. Restore the line and it exits 0 again.

---

## What the check does not cover

- that the hooks **run** and pass, only that they are installed
- that `workspace.dsl` **validates**
- that a Public project's `SECURITY.md` Scope is a *good* threat model
- that private vulnerability reporting is switched on

Those are still yours to check.

---

## Where that run deviated

- The skill says to copy the check script into the project. In that run the copy was blocked by a permission prompt, so the agent ran it from the plugin folder.
- The generated `CLAUDE.md` then held a placeholder path in Quick Commands, not a command you can run.

One run. Whether the block recurs is not established.

---

## Takeaways

- **Ask for a tier**, and say what you have not decided.
- **Start low** and promote when a trigger fires.
- **Run the check yourself.** The exit code is the evidence.
- **Know what it skips**: hooks running, the model validating, the threat model.

<span class="small">Source: the `bootstrap-project` skill and the tutorial "Bootstrap your first project with your agent" in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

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

# How the skills fit together

Twelve skills, organised by the moment in a project's life

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## By moment, not by technology

The skills are grouped by **when** in a project's life the work happens:

- starting it
- giving it structure
- putting quality gates around it
- running it in sprints

They are not grouped by language or tool, because the same moment looks alike across stacks.

You ask your coding agent. The skills are its instructions.

---

## The main path

```mermaid
flowchart LR
  analyze["analyze-project"] --> boot["bootstrap-project"]
  boot --> adrs["setup-adrs"]
  adrs --> hooks["setup-git-hooks"]
  hooks --> plan["plan-sprint"]
  plan --> wrap["wrapup-sprint"]
  wrap --> plan
```

Read the arrows as "usually comes before", not as a pipeline you must follow.

---

## Inception

| Skill | What it does |
|---|---|
| `analyze-project` | SPARK analysis, to validate a project before starting |
| `bootstrap-project` | scaffolds a project at tier t0, t1 or t2 |
| `setup-adrs` | writes the foundational decision records |

---

## Architecture, and quality

| Skill | What it does |
|---|---|
| `setup-architecture-as-code` | C4 modelling with Structurizr DSL |
| `setup-git-hooks` | two-stage hooks: fast on commit, thorough on push |
| `validate-quality-config` | checks the quality configs agree with each other |
| `harden-github-actions` | supply-chain hardening for GitHub Actions |
| `harden-gitlab-ci` | the same intent for GitLab CI |
| `setup-container-security` | hardens container images |

---

## The sprint rhythm

| Skill | What it does |
|---|---|
| `plan-sprint` | writes the sprint plan and points `CLAUDE.md` at it |
| `wrapup-sprint` | retrospective, changelog, release tag, roadmap update |
| `graduate-backlog` | moves the in-repo backlog to a forge tracker once it outgrows one contributor |

`plan-sprint` and `wrapup-sprint` loop: each wrap-up leads to the next plan.

---

## You can enter anywhere

Each skill's "When to Use" and "Related Skills" sections name its neighbours. The arrows come from those.

- A project already running can **add quality gates** without replaying its inception.
- A project can be **promoted** from a lower tier to a higher one.
- Some skills have no fixed predecessor: `setup-container-security` applies whenever a project builds an image.

Start from your situation, not from the top of a list.

---

## Why decisions sit in the middle

`setup-adrs` writes the project's decision records, and other skills point at them.

- The hooks skill implements practices from the development-practices record.
- The sprint skills refer to the record that documents sprint practices.
- A skill that raises a decision, such as an accepted exception to a pinning rule, tells you to record it there.

A later reader finds the reasoning next to the rule.

---

## One exception to forge neutrality

Most skills work across `gh`, `glab` and `tea`, including self-hosted GitLab and Forgejo.

The two `harden-*` skills are tied to one forge **on purpose**. CI hardening controls are properties of a specific CI execution model, "not portable concepts wearing one forge's syntax".

On GitHub the work is to **narrow** an ambient token. On GitLab the job token starts narrow, and the work is to **keep** it narrow. Translating one into the other would give the wrong advice.

---

## Two plugins: building and running

| | `project-orchestration-skills` | `project-maintenance-skills` |
|---|---|---|
| Work | **building**: set up and run sprints | **running**: upkeep after the first release |
| Examples | bootstrap, hooks, sprints | dependency upkeep, triage, releases, security incidents |

The split is by *when* the work happens, not by whether the project is open source. Neither plugin needs the other.

---

## Where the two plugins hand over

- **Going public.** `bootstrap-project` declares private or public. `public-release` owns the checklist for the move.
- **Supply chain.** The audit in `supply-chain` flags gaps in CI. The `harden-*` skills close them.
- **Work organisation.** `graduate-backlog` *establishes* a tracker. `incoming-issue` *operates* it.

---

## Checks come with the skills

Ten scripts ship in the skills' `scripts/` directories. Each skill's Validation section tells you to **run the script** and not to read a list.

You copy the script into your project, run it from the repository root, and read the exit code.

The agent's report is a claim. The exit code is the evidence.

---

## Takeaways

- **Skills follow the moments of a project**: inception, structure, quality, sprints.
- **Arrows mean "usually before".** Enter where your project is.
- **The hardening skills are forge-specific by design.**
- **A second plugin covers running a project**, once it exists.

<span class="small">Source: the "How the skills fit together" and "Why the hardening skills are tied to one forge" pages in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

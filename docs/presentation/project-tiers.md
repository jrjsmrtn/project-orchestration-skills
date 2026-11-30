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

# Project tiers: t0, t1, t2

How much process a project needs, and when it grows

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## Two ways to get process wrong

**Too much, too early.** A weekend prototype under decision records, a roadmap and a docs tree gets abandoned, or filled with text nobody believes.

**None at all.** Decisions are made in a chat window, and the chat is gone when the session ends. What is lost is the *reasoning*.

Tiers answer both: start small, grow when something says so, and keep one property true throughout.

---

## Three tiers, each containing the one below

| Tier | Adds |
|---|---|
| **t0** | `CLAUDE.md`, git, conventional commits |
| **t1** | changelog, the first ADRs, quality hooks |
| **t2** | docs tree, architecture model, roadmap, sprint cadence |

`bootstrap-project` sets a project up at one of them.

Going up adds structure to what is already recorded. The skill calls it *"mechanical, not archaeological"*.

---

## When a project moves up

```mermaid
flowchart LR
  start([New project]) --> t0["t0<br/>guidance file, git,<br/>conventional commits"]
  t0 -- "more than one contributor,<br/>survives two weeks,<br/>first decision worth a record" --> t1["t1<br/>+ changelog, ADRs,<br/>quality hooks"]
  t1 -- "docs need structure,<br/>architecture needs visuals,<br/>sprint-scale planning,<br/>nearing 1.0" --> t2["t2<br/>+ docs tree, architecture,<br/>roadmap and sprints"]
```

Each trigger marks something that stops living in one person's head.

---

## Pick the lowest tier that fits

| Project state | Tier |
|---|---|
| Same-day exploration, weekend prototype | t0 |
| Multi-week solo project, expected to outlive the prototype | t1 |
| Multi-contributor, professional, or upstream-OSS-bound | t2 |
| Existing prototype with chat-only history | t0 now, then promote |

<span class="small">Triggers are guidance. Nothing counts contributors and promotes the project for you.</span>

---

<!-- _class: invert -->

## At every tier, the reasoning is written down

in durable, version-controlled files, when the decision is made.

---

## What each phase does at each tier

| Phase | t0 | t1 | t2 |
|---|---|---|---|
| Docs directory structure | — | — | yes |
| Git initialization | minimal | yes | yes |
| `CLAUDE.md` | yes | yes | yes |
| `CHANGELOG.md` | — | yes | yes |
| Roadmap | — | — | yes |
| `README.md` | optional | yes | yes |

At t1 the skill also invokes `setup-adrs` and `setup-git-hooks`.

---

## A second setting: exposure

The tier measures how mature the *process* is. The distribution profile measures how far the *software travels*.

| Profile | Controls it adds |
|---|---|
| **Private** (default) | baseline hygiene, such as secret scanning |
| **Public** | licence, `SECURITY.md` and coordinated disclosure |
| **`ships-artifacts`** marker | provenance, SBOM, signing |

`ships-artifacts` is a boolean, not a rung.

---

## The two settings are independent

- A **t0 project that is Public** still needs a security policy.
- A **t2 project that is Private** does not.

*"Controls attach to the profile, not the tier, so a project pays only for its actual exposure."*

---

## The declared tier is a claim; the script tests it

The project declares its tier in `CLAUDE.md`. The skill's check script reads it from there.

- The check is cumulative: t2 is checked against t0 and t1 too.
- A tier that disagrees with the file is itself a failure.
- A Public project is also checked for the security policy.

It confirms the artifacts for the tier you claim. It cannot say whether you should be at a different tier.

---

## Takeaways

- **Start at the lowest tier that fits**, and move up when a trigger fires.
- **Tier and exposure are separate settings.** Do not treat them as one scale.
- **The default is t2.** The selection advice says lowest-that-fits, so for a small project say the tier you want.

<span class="small">Source: the `bootstrap-project` skill and the "Why a project grows through tiers" page in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

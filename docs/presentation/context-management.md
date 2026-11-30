---
marp: true
theme: throughline-dark
paginate: true
footer: © 2026 Georges Martin — AI-Assisted Project Orchestration
style: |
  .flow { display: flex; gap: 0.6rem; align-items: stretch; margin: 1rem 0; }
  .flow > div { flex: 1; padding: 0.6rem 0.8rem; border: 2px solid currentColor; font-size: 0.8rem; }
  .flow > .arrow { flex: 0 0 auto; border: 0; align-self: center; padding: 0; font-size: 1.4rem; }
  .small { font-size: 0.75rem; }
  .pele { --pele-bg: var(--tl-canvas, #161616); --pele-fg: var(--tl-text, #f4f4f4); --pele-muted: var(--tl-text-muted, #c6c6c6); --pele-line: var(--tl-border, #6f6f6f); --pele-surface: var(--tl-surface, #262626); --pele-surface-alt: var(--tl-surface-raised, #393939); --pele-border: var(--tl-border, #6f6f6f); --pele-accent: var(--tl-accent, #4589ff); }
  .pele svg { width: 100%; max-height: 380px; }
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "" -->

# How context survives a session

CLAUDE.md → roadmap → sprint plans and retrospectives

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## The problem

A new session starts knowing nothing about your project.

The code says *what is there*. It does not say:

- where the project is heading,
- what is being worked on this week,
- what the last sprint taught you.

Three files hold that, and each one changes at a different rate.

---

## Three layers, three rates of change

| Layer | File | Answers | Changes |
|---|---|---|---|
| 1 | `CLAUDE.md` | What is true now? | Every sprint |
| 2 | `docs/roadmap/roadmap.md` | Where is this going? | Every phase |
| 3 | `docs/sprints/sprint-NNNN-*.md` | What are we doing, what did we learn? | Twice per sprint |

Small and fast-changing at the top. Detailed and slow-changing below.

<span class="small">Sprint cadence is a **t2** feature. At t0 and t1 the status is a single paragraph.</span>

---

## Layer 1 — CLAUDE.md holds the current state

Every session reads it, so it carries a pointer, not the plan itself.

```markdown
## Current Development Status

- **Current Sprint**: Sprint 3 (see docs/sprints/sprint-0003-plan.md)
- **Sprint Goal**: one line
- **Next Milestone**: v0.1.x
```

Between sprints it reads *"Between sprints (Sprint 2 complete)"*, with the latest release.

---

## Layer 2 — the roadmap holds the direction

`docs/roadmap/roadmap.md` has a vision, phases with milestones, and a sprint ledger.

```markdown
### Phase 1: Foundation
**Target**: v0.1.x
- [x] Milestone 1
- [ ] Milestone 2

## Sprint History
| Sprint | Phase      | Version | Summary |
| 1      | Foundation | v0.1.0  | ...     |
```

`plan-sprint` reads the current phase from it. `wrapup-sprint` ticks milestones off.

---

## Layer 3 — a sprint leaves two files

<div class="flow">
<div><strong>Plan</strong><br>goal, phase, target version, deliverables, files</div>
<div class="arrow">→</div>
<div><strong>Retrospective</strong><br>delivered, dropped, key insight, next candidate</div>
</div>

The minimal retrospective is four lines:

```markdown
**Delivered**: yes / partial / no
**Dropped**: anything cut, and why
**Key insight**: one thing future sprints should know
**Next candidate**: what comes next
```

---

## Where decisions live: ADRs

The three layers say what is true, where it is heading and what was learned. They do not say *why*.

`docs/adr/` holds that, one record per decision:

| ADR | Purpose |
|---|---|
| 0001 | How to decide |
| 0002 | How to develop, including sprint practice |
| 0003 | What technology |

- Changes when a decision is made, not every sprint.
- `CLAUDE.md` lists them: *"read these at the start of each AI session"*.

---

## The loop

```mermaid
flowchart LR
  roadmap["roadmap<br/>phases, sprint history"]
  plan["plan-sprint"]
  work["the sprint"]
  wrap["wrapup-sprint"]
  retro["retrospective"]
  claude["CLAUDE.md<br/>current status"]
  roadmap --> plan
  plan -- "writes plan, points to it" --> claude
  plan --> work
  work --> wrap
  wrap --> retro
  retro -- "key insight" --> claude
  wrap -- "ticks milestones" --> roadmap
  wrap -- "marks sprint complete" --> claude
```

Both skills finish by updating `CLAUDE.md`. The next session starts from that file.

---

<!-- _class: invert -->

## The retrospective captures the insight.

## CLAUDE.md makes it actionable.

---

## What gets copied into CLAUDE.md

Only an insight that would change how a later session approaches the code.

- a library quirk that cost an hour
- a module that needs a test seam
- a measured speed-up worth knowing about

Everything else stays in the retrospective, one link away.

---

## Check it, don't trust it

You ask your coding assistant to run the sprint skills. The files are the evidence.

```bash
grep "Current Sprint" CLAUDE.md
ls docs/sprints/sprint-0003-retrospective.*
```

`wrapup-sprint` runs both. Run them yourself after the agent says it is done.

---

## Takeaways

- **Three layers**: status, direction, sprint record.
- **Each at its own rate**, so none goes stale faster than it is touched.
- **Two skills keep them in step**: `plan-sprint` and `wrapup-sprint`.
- **You verify with the files**, not with the agent's summary.

<span class="small">Source: the `plan-sprint`, `wrapup-sprint` and `bootstrap-project` skills in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

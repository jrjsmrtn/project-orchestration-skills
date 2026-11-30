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

# Our SPARK analysis

Deciding whether and how to build, before the first file exists

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## What SPARK is

A structured inception method for judging a project's viability. The `analyze-project` skill runs it with your agent.

- **S**takeholders: who is affected, and who has influence?
- **P**roblem: what are we solving, and where does it stop?
- **A**nalysis: what exists, what are the options, what constrains us?
- **R**isks: what could go wrong, and what do we do about it?
- **K**nowledge: what do we know, and what gaps remain?

---

## When to use it

- at the very beginning of a new project
- when evaluating a significant new feature or system
- **before** `bootstrap-project`, to validate viability
- when pivoting or reassessing an existing project

You bring: the idea, why now, the first stakeholders, and any time or budget limits.

---

## The path through it

```mermaid
flowchart LR
  s["S<br/>Stakeholders"] --> reg["Audience<br/>Registry"]
  s --> p["P<br/>Problem"]
  p --> a["A<br/>Analysis"]
  a --> r["R<br/>Risks"]
  r --> k["K<br/>Knowledge"]
  k --> syn(["Synthesis<br/>and recommendation"])
```

One document comes out: `docs/inception/spark-analysis.md`. The registry is a second, standalone file.

---

## S: stakeholders

| Group | Asked |
|---|---|
| **Primary**: direct users | What do they need? How much influence? How do we engage them? |
| **Secondary**: indirect impact | What is their interest, and how do we inform them? |

Questions to answer: who uses it daily, who runs it, who funds it, who could block it, who holds the domain expertise.

Your agent can research similar projects to find stakeholders that are commonly overlooked.

---

## The Audience Registry

Stakeholders become a standalone reference, `docs/reference/audience-registry.md`. Every later artifact points back to an audience ID.

| Category | Focus |
|---|---|
| **Primary** | using the system |
| **Integration** | connecting to it |
| **Operational** | running it |
| **Contribution** | extending it |

A coverage matrix shows which audience has which artifact: BDD, tutorial, how-to, reference, explanation, C4 element.

---

## P: problem

- a **problem statement** in one or two sentences
- the **current state**, and the **desired future state**
- scope: **in scope**, **out of scope** with the reason, and **deferred**
- **measurable success criteria**

Your agent challenges assumptions and finds edge cases. You set the scope.

---

## A: analysis

- **existing solutions**, and why each is not sufficient
- **technology options**: fit, maturity, team experience, and a decision
- **constraints**: technical, business, organisational
- **dependencies**: what you consume, and the risk if it is unavailable
- **competitors**, if any

At least three technology options are evaluated.

---

## Our addition: upstream acceptance

If the plan depends on a third party **accepting** something, such as an upstream merge or a registry entry, model two questions:

1. *Will they want it?*
2. *What do they require of me?*

The second is usually cheaper to answer, and you can answer it **before any code is written**.

Dependencies model what you **consume**. Upstream acceptance models what you must **satisfy**. They fail in different ways.

---

## What to confirm before building

- **Contribution agreement.** A DCO problem is fixable by amending a commit. A CLA problem may not be yours to fix: an employer's rights are their signature to obtain.
- **AI-contribution policy.** Against a project that bans AI-generated work, unaware effort is wasted entirely.
- **Inbound licence.** Your contribution must be licensable under *their* terms, the opposite direction from the dependency check.
- **Governance and responsiveness.** A welcome contribution can still stall for months.

---

## Finding the AI-contribution policy

`CONTRIBUTING` is where the search usually stops, and not where the policy usually is. Look in five places:

1. a dedicated policy page or in-tree process document
2. the **Code of Conduct**
3. the contribution guide's own AI section
4. the **security or reporting** page
5. the project's **foundation**: check it as well as the project, because it may be a floor

---

## Ask the shape, not the verdict

- Is there a **permitted path**, and who decides?
- Is disclosure required, encouraged or unwanted, and above what threshold?
- In what **format**? Copy the target project's spelling.
- Does it cover **prose** as well as code?
- Can you explain every line under review?

**An absent policy is not permission.** Disclose voluntarily and ask.

<span class="small">Read the project's own page and record the date you read it. Policies change without announcement.</span>

---

## R: risks

A register: description, category, likelihood, impact, score, mitigation.

- categories: technical, schedule, resource, external, organisational
- the **top three** risks, each with why it is critical, a mitigation plan and a contingency
- how risks are tracked, reviewed and owned

---

## K: knowledge

| Section | What it holds |
|---|---|
| **What we know** | validated facts, each with a source |
| **What we assume** | the basis, how to validate it, priority |
| **Knowledge gaps** | impact if unfilled, research approach, owner |
| **Upstream acceptance gaps** | obligations to satisfy, not dependencies to consume |
| **Proof-of-concept needs** | purpose and success criteria |

The upstream acceptance gap is cheap to close and able to invalidate the whole plan, so close it first.

---

## Synthesis: a recommendation

Five dimensions are scored from 1 to 5:

stakeholder alignment, problem clarity, solution feasibility, risk manageability, knowledge readiness.

Then one of:

**Proceed** · **Proceed with Conditions** · **Do Not Proceed**

with conditions for success, immediate next steps with an owner and deadline each, and open questions for stakeholders.

---

## Who does what

| Phase | Your agent | You |
|---|---|---|
| Stakeholders | suggests overlooked ones | validate, prioritise |
| Problem | challenges assumptions, finds edge cases | define scope, set success criteria |
| Analysis | researches, compares technologies | make strategic decisions |
| Risks | brainstorms, suggests mitigations | prioritise, assign owners |
| Knowledge | finds gaps, suggests research | validate assumptions, fill gaps |
| Synthesis | drafts the summary | **make the go or no-go call** |

---

## What it produces, and what comes next

- `docs/inception/spark-analysis.md`
- `docs/reference/audience-registry.md`

It is valid when all five dimensions are covered, scope has boundaries, at least three technology options were evaluated, top risks have mitigations, gaps have research plans, and the recommendation has a rationale.

Next: `bootstrap-project`, then `setup-adrs` for the decisions SPARK surfaced, then `setup-architecture-as-code`.

---

## Takeaways

- **Run SPARK before the first file**, when changing course is cheapest.
- **Turn stakeholders into an Audience Registry** that later artifacts trace to.
- **Ask what a third party requires of you** before you build.
- **Your agent drafts; you make the go or no-go call.**

<span class="small">Source: the `analyze-project` skill in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

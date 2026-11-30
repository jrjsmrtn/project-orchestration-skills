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

# Decision records

How `setup-adrs` gives a project a memory for its decisions

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## Decisions made in a chat are gone

With an AI assistant doing much of the work, decisions made in one session must be understood in the next.

Code says what is there. It does not say **why** it was built that way, or which alternatives were rejected.

An Architecture Decision Record (ADR) writes the reasoning down, in the repository, when the decision is made.

---

## What an ADR holds

The format follows Michael Nygard's:

- **Title**: a short noun phrase
- **Status**: Proposed, Accepted, Deprecated or Superseded
- **Context**: the forces at play, whether technical, business or social
- **Decision**: the response to those forces
- **Consequences**: the context after applying the decision

---

## What warrants an ADR

- technology stack choices
- architectural patterns adopted
- build and deployment approaches
- integration decisions
- security-related choices
- decisions that would be costly to reverse

---

## Four foundational records

| ADR | Purpose | For |
|---|---|---|
| **0001** | **How to decide** | every project |
| **0002** | **How to develop** | every project |
| **0003** | **What technology** | every project |
| **0004** | **How to operate** | infrastructure and hybrid projects, optional |

Skip 0004 for a pure development project, such as a library or a command-line tool.

---

## ADR-0002 holds the development practices

Testing strategy · BDD for user-facing projects · semantic versioning · git workflow · change documentation · architecture as code · documentation framework · sprint-based development · formatting and editor configuration · quality automation · licensing and copyright · code conventions

One record, so every contributor and every agent works to the same rules.

---

## Other skills implement it

```mermaid
flowchart LR
  boot["bootstrap-project"] --> adrs["setup-adrs<br/>writes ADR-0001 to 0003"]
  adrs -- "practices" --> hooks["setup-git-hooks"]
  adrs -- "architecture as code" --> arch["setup-architecture-as-code"]
  adrs -- "sprint practice" --> sprints["plan-sprint<br/>wrapup-sprint"]
```

A skill that changes how the project works has a place to say so. A later reader finds the reasoning next to the rule.

---

## Numbering and format

- Files are named `NNNN-kebab-title.md`, numbered sequentially with no gaps.
- The first line is `# N. Title`, where N is the file's number. This is the adr-tools form that Structurizr's `!adrs` import needs.
- Check the highest existing number before creating one, to prevent conflicts.

---

## The index, and one trap

`docs/adr/index.yml` lists the foundational records: id, file, title, purpose and status.

**Do not put a `README.md` in `docs/adr/`.** The adr-tools importer parses every `.md` file there, and fails on markdown that is not an ADR. The YAML index is safe, because only `*.md` is parsed.

---

## An existing project

Records are written **from** the existing `CLAUDE.md` sections and the commit history.

The skill says not to invent rationale.

A project promoted from t0 to t1 gets its first records this way. The history already holds the reasoning, and the ADR gives it a stable home.

---

## Third-party code is a decision too

A project that vendors, bundles, statically links or ships a container image containing others' code gets a `LICENSING.md` and an ADR, **whether or not it is public today**.

A permissive wrapper does not make the shipped artifact permissive. Identify the **copyleft floor**, the most restrictive licence governing the aggregate, and record the intended distribution mode.

---

## Do not read the list; run the check

`scripts/check-adrs.sh`, run from the repository root. Exit 0 means every check passed, and warnings do not fail it. Exit 1 means at least one failed.

- **each ADR**: file name, `# N. Title` first line, a real non-future `Date:`, a recognised `## Status`, the three required sections, no template placeholder left
- **the directory**: no non-ADR markdown, unique numbers, 0001 to 0003 present
- **the index**: present, and each entry agrees with its ADR

---

## What the check does not cover

- that ADR-0002 **fits the project's stack**. It can only tell that the template was filled in.
- that ADR-0003's **reasoning is sound**. It checks only that alternatives are mentioned.

Run against real ADR logs, it found real drift: an index that listed a record as Proposed after the ADR was Accepted.

---

## Takeaways

- **Write the reasoning down when you decide**, in the repository.
- **Three records for every project**: how to decide, how to develop, what technology.
- **Other skills point at the records**, so rules and reasons stay together.
- **Run `check-adrs.sh`** and read the exit code. It cannot judge whether the reasoning is good.

<span class="small">Source: the `setup-adrs` skill in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

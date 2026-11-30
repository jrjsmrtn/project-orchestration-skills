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

# The exposure axis

How far the software travels, and what that obliges

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## Two questions, kept apart

| Setting | Question | Values |
|---|---|---|
| **Tier** | How mature is the *process*? | t0, t1, t2 |
| **Distribution profile** | How far does the *software travel*? | Private, Public |

`bootstrap-project` asks for both at inception.

Compliance duties follow the second one.

---

<!-- _class: invert -->

## A mature internal tool has no external obligations.

## An early public library incurs them the moment it ships.

---

## Controls attach to the profile

```mermaid
flowchart LR
  subgraph maturity[Maturity: the tier]
    tier["t0, t1 or t2"] --> process["Process artifacts<br/>how much structure"]
  end
  subgraph exposure[Exposure: the profile]
    profile["Private or Public"] --> controls["Compliance controls<br/>licence, SECURITY.md,<br/>coordinated disclosure"]
    marker["ships-artifacts marker"] --> release["Release controls<br/>provenance, SBOM, signing"]
  end
```

A project pays only for its actual exposure.

---

## What each setting adds

| Profile or marker | Trigger | Adds |
|---|---|---|
| **Private** (default) | internal, homelab, work in progress | baseline hygiene, such as secret scanning |
| **Public** | open-sourced on a public forge **and** licensed | licence, `SECURITY.md` and coordinated disclosure |
| **`ships-artifacts`** | publishes built packages or images, or signed release binaries | provenance, SBOM, signing, trusted publishing |

---

## Public means public and licensed

Going Public *is* making the source redistributable, so licensing is part of the gate.

There is no separate "distributed" level.

<span class="small">`ships-artifacts` is a marker, not a step above Public.</span>

---

## `ships-artifacts` is a boolean, not a rung

Set it when going public, later, or never.

Set it if you will publish built packages or images to a registry (Hex, PyPI, GHCR, containers), or signed release binaries.

The release controls come from `harden-github-actions` and `wrapup-sprint`.

---

## Independent of the tier

| | Private | Public |
|---|---|---|
| **t0** | baseline | + security policy |
| **t2** | baseline | + security policy |

A t0 project that is Public still needs `SECURITY.md`. A t2 project that is Private does not.

---

## Where it is recorded

In `CLAUDE.md`, under `## Project Context`:

```markdown
- **Distribution profile**: Private | Public  (ships-artifacts: yes | no)
```

The check script reads the profile from that line, or from a `--public` flag.

---

## What the check tests for Public

`check-bootstrap.sh` fails a Public project unless:

- `SECURITY.md` has a "Reporting a Vulnerability" section,
- it names a private channel,
- its Scope is filled in: not the placeholder, and 20 words or more,
- no template placeholders remain,
- `CLAUDE.md` records the profile.

<span class="small">Not checked: that private reporting is switched on, or that the Scope is a good threat model.</span>

---

## Moving from Private to Public

The skill covers only the security policy.

The full go-public checklist (contributing guide, code of conduct, licence verification, CI) belongs to `public-release`, in the sibling plugin `project-maintenance-skills`.

---

## Guidance, not legal advice

- **Public** maps to the EU Cyber Resilience Act's duties for open-source stewards, and to OpenSSF Best Practices.
- **`ships-artifacts`** maps to SLSA and to trusted publishing.
- The commercial case, placing a product on the EU market for pay, is out of scope.

---

## Takeaways

- **Two settings**: the tier is process maturity, the profile is exposure.
- **Controls follow exposure**, so a project pays only for what it actually does.
- **`ships-artifacts` is a flag**, not a third level.
- **The check reads what you declared**, so record it in `CLAUDE.md`.

<span class="small">Source: the `bootstrap-project` skill and the "Why a project grows through tiers" page in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

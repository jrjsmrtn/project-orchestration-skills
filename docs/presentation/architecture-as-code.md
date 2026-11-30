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

# Architecture as code

A C4 model in text, validated like source, scaffolded by `setup-architecture-as-code`

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## Treat architecture like source code

| Traditional diagrams | Architecture as code |
|---|---|
| drawn in a GUI | defined in a text DSL |
| updated by hand | validated automatically |
| binary files | text files, friendly to version control |
| diverge from reality | a single source of truth |
| hard to review | reviewable in a pull request |

---

## The stack

- **Modelling approach**: the C4 model
- **Language**: the Structurizr DSL
- **Validation and inspection**: the `structurizr/structurizr` container, pinned to a **dated tag** because `latest` moves
- **Runtime**: the most native OCI runtime available: Apple `container`, `wslc` on Windows, else podman or Docker
- **Viewer**: the image's `local` subcommand

---

## The four C4 levels

| Level | Name | Purpose |
|---|---|---|
| 1 | **System context** | the system in its environment |
| 2 | **Container** | deployable units |
| 3 | **Component** | internal structure |
| 4 | **Code** | class or module level, often generated |

Start with levels 1 and 2. Add components only when needed.

---

## What you ask, and what it needs

> Set up architecture as code for this project.

Your agent needs:

1. the project name and a one-to-two sentence description
2. the key users and personas
3. the external systems it integrates with
4. the main containers: applications, databases, services
5. the technology stack

---

## The layout

```text
architecture/
├── workspace.dsl
├── shared/
├── docs -> ../docs
└── README.md
```

The `docs` symlink is required: Structurizr restricts `!adrs` and `!docs` paths to the DSL file's own directory or its subdirectories, so it cannot reach `docs/` otherwise.

---

## How the model reaches your docs

```mermaid
flowchart LR
  dsl["architecture/workspace.dsl"] --> link["architecture/docs<br/>symlink to ../docs"]
  link --> adr["docs/adr<br/>!adrs"]
  link --> arch["docs/architecture<br/>!docs"]
```

The model shows your decision records and architecture notes beside the diagrams.

---

## Why `docs/architecture`, not `docs/explanation`

Structurizr silently **strips h1 headings**: it generates the h1 from the element's name.

Diátaxis pages use h1 as their title. Pointing `!docs` at a Diátaxis directory would lose those titles.

So Structurizr's documents live in their own directory, in files that start at h2.

---

## Five `just` recipes

| Recipe | Does |
|---|---|
| `just validate-architecture` | the model parses |
| `just inspect-architecture` | Structurizr's rules; the exit status is the number of violations |
| `just view-architecture` | browse the model on loopback |
| `just export-architecture` | PlantUML into `architecture/diagrams/`, git-ignored |
| `just export-architecture-json` | JSON into `architecture/workspace.json`, git-ignored |

---

## Pin a dated tag

`latest` moves. A newer release can reject a model an older one accepted.

The recipes read the image from `STRUCTURIZR_IMAGE`, defaulting to a dated tag, and the runtime from `CONTAINER_RUNTIME`, defaulting to the first of `container`, `wslc`, `podman` and `docker` found.

---

<!-- _class: invert -->

## The viewer has no authentication.

## So it listens on loopback only.

---

## Why the viewer recipe is shaped this way

Verified on 2026-11-27 against the pinned image, under Apple `container`. An earlier version:

- published its port to the **whole network**
- mounted the **project root**, exposing `.git` and git-ignored files such as `CLAUDE.local.md`
- logged `Creating workspace.dsl` and served a **new, empty** workspace instead of the model

---

## What it does now

- listens on `127.0.0.1` only
- mounts `architecture/` as the data directory
- mounts `docs/` **read-only**, where the symlink points
- leaves `.git` and `CLAUDE.local.md` unmounted

The page answers on loopback and not on the LAN address, and the `workspace.json` the viewer writes holds the model with its ADRs and docs.

---

## Reading the results

- **`just validate-architecture`** exits 0 on success and prints nothing of its own. A parse error is printed with its line number.
- **`just inspect-architecture`** exits with the **number of violations**, so 0 is clean.

Validate in CI. Check the exit status, not the absence of output.

---

## Habits that keep it honest

1. **The model is the source of truth.** Diagrams are outputs.
2. **Start simple**: context and container views first.
3. **Validate in CI.**
4. **Review architecture changes in pull requests.**
5. **Keep descriptions to one or two sentences.**
6. **Do not commit exported diagrams.** Generate them on demand.

---

## When one workspace grows too large

Split into focused workspaces, one per subsystem:

- the **master** shows all subsystems at container level
- each **focused** workspace promotes its subsystem with full detail, and declares the others as one-line sibling stubs
- each repeats `!adrs` and `!docs`, because they are not inherited
- styles are shared with `!include`

Sibling stubs are not shared, because Structurizr errors on duplicate identifiers.

---

## Your agent and you

| Your agent can | You lead on |
|---|---|
| draft the first `workspace.dsl` from the description | major architectural decisions |
| add containers and components | strategic technology choices |
| suggest relationships between elements | whether the model matches the business |
| review changes for consistency | |

Text, structure and automatic validation make the DSL easy for an agent to change safely.

---

## Takeaways

- **Model the architecture in text**, and validate it like source.
- **Link it to your ADRs and docs** through the symlink.
- **Pin a dated image tag.**
- **Keep the viewer on loopback.** It has no authentication.
- **Read exit statuses**, not the absence of output.

<span class="small">Source: the `setup-architecture-as-code` skill in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

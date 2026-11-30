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

# Development best practices

One record that says how a project is built, and the skills that enforce it

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## One record: how to develop

`setup-adrs` writes **ADR-0002, "Adopt Development Best Practices"**, for every project.

It states the practices that enable high-quality, maintainable code and support AI-assisted work:

- consistent practices across development sessions
- clear guidance for AI assistants on the standards
- quality gates that catch issues early

---

## Scale it to the project

*"A small CLI tool needs about 100 lines; a multi-subsystem application may need 300 to 700."*

Include only the sections that apply. A library omits BDD. A private project skips licensing.

Your agent proposes it, and you strike what does not fit.

---

## Twelve practices, 1 to 4

| Practice | The default |
|---|---|
| **Testing** | TDD (red, green, refactor); unit and integration tests apart; above 80% coverage for core logic |
| **BDD** | Gherkin features, for user-facing projects only |
| **Versioning** | SemVer; `0.1.x` during development; no 1.0 until a stated condition |
| **Git workflow** | Gitflow branches; Conventional Commits |

---

## Twelve practices, 5 to 8

| Practice | The default |
|---|---|
| **Change documentation** | Keep a Changelog, updated with each version bump |
| **Architecture as code** | C4 models in `docs/architecture/`, validated with the Structurizr container |
| **Documentation** | Diátaxis: tutorials, how-to, reference, explanation |
| **Sprints** | lightweight, aligned with roadmap phases; a plan and a retrospective each |

---

## Twelve practices, 9 to 12

| Practice | The default |
|---|---|
| **Formatting** | `.editorconfig`; dprint or prettier; the ecosystem's formatter |
| **Quality automation** | git hooks, with CI repeating them |
| **Licensing** | REUSE, for projects meant for open-source release |
| **Code conventions** | project-specific patterns; omit until some exist |

---

## Quality automation, in three tiers

| Where | Runs |
|---|---|
| **Pre-commit**, under 30 seconds | formatting check, markdown formatting check, secret scanning |
| **Pre-push** | linting, type checking, dependency scanning, fast tests |
| **CI** | everything above, plus integration tests and coverage |

lefthook is preferred, with the pre-commit framework as the alternative.

---

## From a sentence to a gate

```mermaid
flowchart LR
  adr["ADR-0002<br/>states the practice"] --> hooks["setup-git-hooks<br/>makes it a gate"]
  hooks --> validate["validate-quality-config<br/>checks the configs agree"]
  hooks --> check["check-hygiene.sh<br/>tests lockfiles and .gitignore"]
```

*"Enforced, not just prescribed."* For licensing, `reuse lint` runs as a git hook and as a CI job.

---

## Code conventions: the project's own rules

Patterns that AI and human contributors should follow. The skill's examples:

- struct ordering, validation patterns, error handling
- test addresses from the documentation ranges: RFC 5737 for IPs, RFC 7042 for MACs, RFC 2606 for domains
- naming and module organisation

Leave the section out if no conventions exist yet.

---

## Ecosystem-specific choices

Confirmed during bootstrap, then added to the record:

| Ecosystem | Examples |
|---|---|
| **Elixir** | ExUnit and StreamData, `mix format`, `mix credo --strict`, Dialyzer |
| **Python** | pytest, ruff, mypy in strict mode |
| **Rust** | `cargo test` and proptest, `cargo fmt`, `cargo clippy` |

For mature or security-sensitive projects, add supply-chain practices: SLSA, EEF Ægis, OpenSSF.

---

## What it costs

**Positive**
- consistent practices across sessions
- clear guidance for AI assistants
- automated enforcement reduces review burden

**Negative**
- initial setup overhead for the tooling
- ecosystem-specific costs, such as Dialyzer's PLT build time or mypy's strictness ramp-up

---

## What the check can and cannot tell you

`check-adrs.sh` confirms ADR-0002 exists, is well formed, and has no template placeholder left.

It **cannot** tell whether ADR-0002 **fits your project's stack**. It can only tell that the template was filled in.

That judgement is yours.

---

## Takeaways

- **One record says how the project is built**, so every contributor and agent works to the same rules.
- **Scale it.** Keep the sections that apply.
- **Prescribe less, enforce more.** A practice that no hook or CI job checks is a sentence.
- **Review what your agent proposes.** No script can tell whether the practices fit.

<span class="small">Source: the `setup-adrs` skill (ADR-0002) in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

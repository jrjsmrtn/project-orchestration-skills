<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Presentations

Slide decks about the plugin, written in [Marp](https://marp.app) Markdown. They are not part of the
four Diátaxis quadrants: a deck is a talk, and each one points back to the page that holds the detail.

Read them in this order, or jump to the one you need.

## Start here

| Deck | About |
|---|---|
| [How the skills fit together](how-the-skills-fit-together.md) | The twelve skills by moment in a project's life, why the hardening skills are forge-specific, and where the two plugins hand over. |
| [Project tiers](project-tiers.md) | What t0, t1 and t2 add, when a project moves up, and how the tier differs from the distribution profile. |
| [The exposure axis](exposure-axis.md) | The distribution profile: Private, Public and the `ships-artifacts` marker, what each adds, and why it is separate from the tier. |

## Starting a project

| Deck | About |
|---|---|
| [Our SPARK analysis](spark-analysis.md) | The five SPARK phases that `analyze-project` runs before a project starts, the Audience Registry, and the upstream-acceptance check. |
| [Scaffolding with bootstrap-project](scaffolding-with-bootstrap-project.md) | What you ask your agent, what each tier scaffolds, and how you check the result yourself. |
| [Decision records](decision-records.md) | What `setup-adrs` writes: the four foundational ADRs, how other skills point at them, and what `check-adrs.sh` does and does not test. |
| [Development best practices](development-best-practices.md) | The twelve practices in ADR-0002, how much of it to keep, and how the quality skills turn it into gates. |
| [Architecture as code](architecture-as-code.md) | A C4 model in the Structurizr DSL, how `setup-architecture-as-code` lays it out and links it to your ADRs, and why its viewer listens on loopback only. |

## Quality

| Deck | About |
|---|---|
| [Scaffolding QA configuration](scaffolding-qa-configuration.md) | How `setup-git-hooks` and `validate-quality-config` set up two-stage gates, keep their configs consistent, and fail when a gate cannot run. |
| [Checks that fail instead of instruct](checks-that-fail-instead-of-instruct.md) | Why the skills ship scripts that exit non-zero, and how a check is proved capable of failing. |
| [Hardening GitHub Actions](hardening-github-actions.md) | Pin what runs, minimise what it can do, verify what it fetches: the controls in `harden-github-actions`, and the check that resolves every pin's comment. |
| [Container security](container-security.md) | Pin, verify, minimise, drop privileges, scan: the controls in `setup-container-security`, and the check that fails on an unpinned base or a root runtime. |

## Day to day

| Deck | About |
|---|---|
| [Context management](context-management.md) | How `CLAUDE.md`, the roadmap, the ADRs and the sprint plans and retrospectives keep a project's context across sessions. |

## Build a deck

The decks use the `throughline-dark` Marp theme. A copy of it is in [`theme/`](theme/README.md), so a deck builds
without the project it came from. A ` ```mermaid ` block in a deck is rendered to SVG by
[Pele](https://github.com/obsidianmd/pele), which the diagram test already installs, and takes its colours and fonts
from the matching Pele theme in `theme/pele/`, which the build inlines into the deck. A deck's front matter sets no
diagram colours of its own. You need `marp` on your
`PATH`, or run `npm ci --ignore-scripts --prefix site` and put `site/node_modules/.bin` on it.

```bash
npm ci --ignore-scripts --prefix tests/diagrams
node docs/presentation/build.mjs docs/presentation/context-management.md
```

This writes `context-management.html` beside the source. The HTML is not committed. To use a newer theme from a
checkout of the author's own theme project instead, set `THROUGHLINE=/path/to/that/checkout`.

With [`just`](https://just.systems) installed, `just deck docs/presentation/context-management.md` runs the same
command.

## Build the whole site

```bash
npm ci --ignore-scripts --prefix tests/diagrams
npm ci --ignore-scripts --prefix site
node site/build.mjs
```

This writes every page under `docs/` and every deck to `site/_site/`, and fails on a relative link or anchor that
does not resolve. The `Pages` workflow runs the same command on every pull request that touches `docs/` or
`site/`, and deploys it to GitHub Pages from `main`.

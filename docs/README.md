<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Documentation

This documentation follows the [Diátaxis](https://diataxis.fr/) framework, which separates four
kinds of writing because they serve different needs: tutorials (learning by doing), how-to guides
(solving a problem), reference (looking something up) and explanation (understanding why).

A directory appears here when it has something in it.

## Explanation

Background on why the plugin works the way it does. Read these to understand, not to follow steps.

- [Why the skills ship checks, not just instructions](explanation/why-checks-fail-instead-of-instruct.md)
  — why a control is a script that fails rather than a sentence that instructs, and where prose
  is still the right tool.
- [How a check is built and proved](explanation/how-a-check-is-built-and-proved.md)
  — why a script is not trusted because it exists, and how the plugin tests its own checks.
- [How the skills fit together](explanation/how-the-skills-fit-together.md)
  — how the skills are grouped by moment in a project's life, and how this plugin and
  `project-maintenance-skills` divide the work.
- [Why a project grows through tiers](explanation/why-projects-graduate-through-tiers.md)
  — why `bootstrap-project` sets a project up at t0, t1 or t2, and why exposure is a separate
  setting from maturity.
- [Why the hardening skills are tied to one forge](explanation/why-hardening-is-forge-specific.md)
  — why `harden-github-actions` and `harden-gitlab-ci` are siblings and not one skill, and what
  neither covers.

## Tutorials

Learn by doing, start to finish.

- [Bootstrap your first project with your agent](tutorials/bootstrap-a-project-with-your-agent.md)
  — ask your agent to set up a t0 project, then check its work yourself.
- [How a check works, by hand](tutorials/how-a-check-works-by-hand.md)
  — run one check on a tiny project, watch it fail, fix it, and break it on purpose.

## How-to guides

Steps for a task you already have.

- [How to run a check in your project](how-to/run-a-check-in-your-project.md)
  — copy a skill's script into a project, run it, and read the result.
- [How to make a check run before every push](how-to/make-a-check-run-before-every-push.md)
  — ask your agent to wire a check into a pre-push hook, then confirm yourself that it blocks.
- [How to fix a failing check](how-to/fix-a-failing-check.md)
  — hand a failing check to your agent, then confirm the project changed and the check did not.

## Reference

Things to look up.

- [Script reference](reference/scripts.md)
  — the usage, exit codes and scope of every check the skills ship, quoted from the scripts' own
  header comments. Generated, so it cannot disagree with them.

## Presentations

Slide decks, outside the four quadrants. See [presentations](presentation/README.md).

- [Context management](presentation/context-management.md) — how `CLAUDE.md`, the roadmap, the ADRs and
  the sprint documents carry a project's context from one session to the next.
- [Project tiers](presentation/project-tiers.md) — what t0, t1 and t2 add, when a project moves up, and how
  the tier differs from the distribution profile.
- [The exposure axis](presentation/exposure-axis.md) — the distribution profile: Private, Public and the
  `ships-artifacts` marker, and why it is separate from the tier.
- [Scaffolding with bootstrap-project](presentation/scaffolding-with-bootstrap-project.md) — what you ask your
  agent, what each tier scaffolds, and how you check the result yourself.
- [Scaffolding QA configuration](presentation/scaffolding-qa-configuration.md) — two-stage hooks, one reference
  document, and gates that fail when they cannot run.
- [Checks that fail instead of instruct](presentation/checks-that-fail-instead-of-instruct.md) — why the skills
  ship scripts that exit non-zero, and how a check is proved capable of failing.
- [Our SPARK analysis](presentation/spark-analysis.md) — the five phases `analyze-project` runs before a project
  starts, the Audience Registry, and the upstream-acceptance check.
- [How the skills fit together](presentation/how-the-skills-fit-together.md) — the skills by moment in a project's
  life, and where this plugin hands over to `project-maintenance-skills`.
- [Decision records](presentation/decision-records.md) — the foundational ADRs `setup-adrs` writes, how other
  skills point at them, and what `check-adrs.sh` tests.
- [Development best practices](presentation/development-best-practices.md) — the twelve practices in ADR-0002,
  and how the quality skills turn them into gates.
- [Hardening GitHub Actions](presentation/hardening-github-actions.md) — pin, minimise, verify, and the check that
  resolves every pin's comment.
- [Architecture as code](presentation/architecture-as-code.md) — a C4 model in the Structurizr DSL, and how
  `setup-architecture-as-code` lays it out.
- [Container security](presentation/container-security.md) — pin, verify, minimise, drop privileges, scan, and the
  check behind it.

## Elsewhere

- The [README](../README.md) lists the skills and how to install them.
- Each skill's `SKILL.md` in [`skills/`](../skills/) is its working instructions.

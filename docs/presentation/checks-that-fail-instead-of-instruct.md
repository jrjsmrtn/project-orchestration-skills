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

# Checks that fail instead of instruct

Why the skills ship scripts, and why a script is not trusted because it exists

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## A sentence has no failure mode

The easiest way to add a control is a sentence:

- "make sure the actions are pinned to a commit SHA"
- "verify the package builds cleanly"
- "check the history for secrets before going public"

If the sentence was followed, nothing marks it. If it was skipped, nothing marks that either.

The two outcomes look the same, so nobody learns which one happened.

---

## An agent makes it worse

An agent following a skill is the reader most likely to produce something that **looks** compliant: fluent, plausible, and wrong in a way that only running it reveals.

A check that runs does not care how convincing the output was.

---

## What the evidence looked like

A full project build in July 2026 used the skills throughout. Three things went wrong where prose was the only guard:

- **Action SHAs** were required by a skill, and were written from memory anyway, twice, in a session about supply-chain integrity.
- **A `--require-hashes` install** was written as instructed and could not work, because the example left out the step that generates its lockfile.
- **A roadmap template's milestone labels** collided with real version numbers, and nothing noticed until a release contradicted the README.

---

## What caught the defects that were caught

Things that **could fail**:

- a vulnerability scanner failing the build
- a schema-conformance job
- a search across every workflow after a fix to two of them
- an assertion about what an SBOM described
- a checklist of commands that was actually run

Prose carries the *why*. What it lacks, when it is the only thing present, is a way to be wrong out loud.

---

## The order the skills work down

```mermaid
flowchart LR
  need(["A control is needed"]) --> gate["1. A gate<br/>fails without<br/>a person reading"]
  gate --> list["2. A runnable checklist<br/>commands with<br/>expected output"]
  list --> cmd["3. A resolvable command<br/>the value is never<br/>typed by hand"]
  cmd --> prose["4. Prose<br/>the reasoning, and what<br/>only judgement settles"]
```

A skill stops at the first rung that can be built. Prose is a legitimate place to end up.

---

## What a shipped check looks like

- **It exits non-zero when a check fails**, so a hook or CI step can stop on it.
- **It fails closed.** The pin checker's header: *"2, not 0, when it cannot run or finds no `uses:` — a checker that checked nothing passed nothing."*
- **It says what it does not check.** The bootstrap check leaves things to you "because they need a person, a container runtime or a forge".

---

<!-- _class: invert -->

## A green result proves only what was asserted.

---

## The checks were wrong too

The plugin's changelog records two:

- **The pin checker** resolved a `# <tag>` comment through an endpoint that answers for *any* reference. A comment repeating the pinned SHA, or naming a branch, resolved to itself and passed.
- **The hygiene check** silently skipped some install commands, because a search pattern beginning with `--` was read as an option.

Both are the opening problem, one level up: a check that passes without having checked.

---

## Who checks the checker?

A check ships only after it has been shown capable of failing, for the right reason. Four kinds of evidence, each covering a gap the others leave:

1. **Planted faults**
2. **Real projects**
3. **Breaking a rule on purpose**
4. **Old against new**

---

## Planted faults, and real projects

**Planted faults.** A suite builds a throwaway repository, plants a known fault, and asserts the check reports it. Cases that must fail sit beside cases that must pass. It is the cheapest evidence, and the easiest to fool: the author wrote both the fixtures and the check.

**Real projects.** Run the check read-only on real projects. It finds what fixtures cannot, because those projects were written by people who did not know what the check expected. What they teach goes back into the suite.

---

## Breaking a rule on purpose, and old against new

**Breaking a rule.** Remove one rule from the script and run the suite. If nothing goes red, the suite was not testing that rule. A test that cannot fail is worse than none, because it looks like coverage.

**Old against new.** When a script is rewritten with no meant change, run both over the same real projects and compare output and exit codes. A difference is the finding. In one case, quoting a list the script split on purpose broke eleven cases.

---

## How the pieces fit

```mermaid
flowchart LR
  draft["Draft<br/>the check"] --> plant["Planted<br/>faults"]
  plant --> real["Real projects<br/>read-only"]
  real -- "wrong answer:<br/>fix, add a case" --> plant
  real --> mutate["Break a rule<br/>on purpose"]
  mutate -- "suite stays green:<br/>strengthen it" --> plant
  mutate --> ship(["Ship"])
```

A check is meant to ship only when both kinds of evidence agree.

---

## Where the skills stay as prose

Scope boundaries, architecture choices and audience analysis depend on judgement.

Forcing them into checklists would produce theatre: boxes ticked with nothing behind them.

The risk runs the other way too. A skill that becomes a wall of commands is as unread as a wall of prose.

---

## What it costs

- **Checks are tied to an ecosystem.** "Pin your toolchain" is universal; a check for it is specific to a language or a forge.
- **Checks need maintaining.** A check that fails when nothing is wrong teaches people to bypass it.
- **Hooks can be bypassed**, with `--no-verify`.
- **A check is not a review.** Passing means the mechanical half is sound.
- **It is not a proof.** The suites encode what the author understood, and the real projects are a limited sample.

---

## Takeaways

- **Prefer a check that fails** over a sentence that instructs.
- **Work down the order**: gate, runnable checklist, resolvable command, prose.
- **A check that has only passed is unproven.** Plant a fault and see it fail.
- **A wrong answer on your project is useful.** Report it; the fix is a new case in the suite.

<span class="small">Source: "Why the skills ship checks, not just instructions" and "How a check is built and proved" in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

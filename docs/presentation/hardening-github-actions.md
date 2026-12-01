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

# Hardening GitHub Actions

Pin what runs, minimise what it can do, verify what it fetches

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## The threat

A CI job runs third-party code, actions and installed tools, with a `GITHUB_TOKEN` and often OIDC.

- A mutable action tag such as `@v4` can be **repointed** to malicious code.
- An over-privileged token can push commits, publish packages, or exfiltrate secrets.
- An unverified `curl | sh` install can be swapped upstream.

---

## Three threats, three controls

```mermaid
flowchart LR
  t1["Mutable action tag<br/>can be repointed"] --> c1["Pin<br/>to a full commit SHA"]
  t2["Over-privileged token"] --> c2["Least privilege<br/>read-only by default"]
  t3["Unverified install<br/>piped into a shell"] --> c3["Verify<br/>pinned and checked"]
```

`harden-github-actions` is your agent's instructions for all three.

---

## What you ask, and what it needs

> Harden the GitHub Actions workflows in this project.

The skill needs three things:

1. the **workflow files**, in `.github/workflows/`
2. the **release model**: does the project publish artifacts, images or packages, or is it internal only?
3. the **repository visibility**: public or private

---

## Pin every action

Every `uses:` points at a **full 40-character commit SHA**, with a trailing tag comment.

```yaml
# Good: immutable, readable
- uses: actions/checkout@<40-hex commit sha> # v7.0.0

# Bad: a mutable tag
- uses: actions/checkout@v4
```

---

## Never write a SHA from memory

Resolve it. Ask for the **tag**, not for `commits/<name>`, because that endpoint also answers for a branch name or a bare SHA.

```bash
gh api repos/actions/checkout/git/ref/tags/v4.2.2 --jq '.object.type + " " + .object.sha'
```

`commit <sha>`: pin it. `tag <sha>`: an annotated tag. Follow it, and pin what it reaches.

A wrong SHA is precisely the failure pinning exists to prevent.

---

## The Dependabot hazard

Dependabot keeps the `# vX.Y.Z` comment as it was. Observed in August 2026: it moved a pin from a `v3` SHA to the SHA of `v4.37.6`, and left the comment reading `# v3`.

The workflow then ran v4 code labelled v3. In review the diff shows a SHA change and an unchanged comment, which looks exactly like a normal bump.

So label each pin with an **exact patch tag**, and **assert the label is true in CI**.

---

## A comment is a claim; the script resolves it

`scripts/check-action-pins.sh` checks that every `uses:` is a 40-hex SHA with a tag comment, and that **the tag resolves to that SHA**.

| Exit | Meaning |
|---|---|
| **0** | all pins true |
| **1** | an unpinned, unlabelled or mislabelled action |
| **2** | it could not run: a failure, not a pass |

---

## The check was wrong once

An earlier version asked `commits/<comment>`. That endpoint answers for any reference, so a comment that repeated the SHA, or named a branch, resolved to itself and passed.

It now resolves the comment as a **tag**, following an annotated tag to its commit.

Proven against live GitHub tags: a correct pin gives 0. A mislabelled SHA, a mutable tag, a missing comment and an unresolvable tag each give 1. No `uses:` at all, or `gh` off `PATH`, gives 2.

<span class="small">Not yet run as a GitHub Actions job, the skill says so.</span>

---

## Least-privilege token permissions

A read-only default at the top of every workflow:

```yaml
permissions:
  contents: read
```

Then elevate **per job**, only where a job genuinely needs to write.

---

## When to elevate

| Add this | Only for |
|---|---|
| `id-token: write` | OIDC signing or publishing |
| `contents: write` | jobs that create releases or tags |
| `packages: write` | publishing to a registry |
| `security-events: write` | uploading a SARIF result |

---

## Harden the checkout

On any workflow with elevated permissions, or that handles releases, stop the checkout from leaving credentials on disk:

```yaml
- uses: actions/checkout@<40-hex commit sha> # v7.0.0
  with:
    persist-credentials: false
```

---

## Verify what you install

In order of preference:

1. a **SHA-pinned setup action**, the best
2. a **pinned version plus a checksum** for a downloaded binary
3. a **pinned package version**
4. a **hash-verified install** where the ecosystem has one, the strongest form of 3

No `curl | sh`, and no `version: latest`.

---

## Release provenance, and the one exception

For projects that ship artifacts, SLSA build provenance is attached at release. The generator, `slsa-framework/slsa-github-generator`, **must be referenced by version tag**, not by SHA, because it verifies its own release tag.

That is the one sanctioned exception to the pin rule. Record it in an ADR and in a comment on the line.

SBOM and signing at release belong to `wrapup-sprint`.

---

## Everything else

- **OpenSSF Scorecard**, to grade the supply-chain posture continuously
- **dependency review** on pull requests
- **`concurrency`** to cancel superseded runs
- **`timeout-minutes`** on every job, because a runaway job holds a token
- **short artifact retention**
- optional **egress control** and **CodeQL** scanning

---

## GitHub-specific by design

These controls are properties of the GitHub Actions execution model: actions resolved by mutable ref, an ambient token, and OIDC-backed provenance.

- GitLab CI has a sibling skill, `harden-gitlab-ci`. It is not a translation.
- Forgejo and Gitea Actions are out of scope. The controls do not carry over unchanged, and the skill says so rather than approximating.

---

## Run the checks

```bash
grep -rnE 'uses:.*@(v[0-9]|main|master|latest)' .github/workflows/ | grep -v slsa-github-generator
scripts/check-action-pins.sh
grep -rnE 'curl.*\|\s*(sh|bash)' .github/workflows/
```

The first and third should print nothing. The script should exit 0, and an exit of 2 means it did not run.

<span class="small">Or ask your agent to run them, and read the output yourself.</span>

---

## Takeaways

- **Pin, minimise, verify.**
- **Resolve a SHA, never type it.**
- **Label with an exact tag, and assert the label.** Dependabot will not.
- **Read-only by default**, with narrow per-job elevation.
- **A check that could not run is a failure.**

<span class="small">Source: the `harden-github-actions` skill in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

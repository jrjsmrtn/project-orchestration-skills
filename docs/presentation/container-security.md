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

# Container security

Pin, verify, minimise, drop privileges, scan

<span class="small">© 2026 Georges Martin — AI-Assisted Project Orchestration</span>

---

## The threat

A container bakes in a base image, fetched packages and binaries, and a runtime user.

- A **mutable base tag** can be repointed upstream.
- An **unverified** `curl … | install` can be swapped.
- A **root runtime** turns any escape into host-level access.

---

## Five controls

```mermaid
flowchart LR
  pin["Pin<br/>the base by digest"] --> verify["Verify<br/>what you fetch"]
  verify --> min["Minimise<br/>multi-stage build"]
  min --> drop["Drop privileges<br/>non-root USER"]
  drop --> scan["Scan<br/>grype and an SBOM"]
```

`setup-container-security` is your agent's instructions for all five.

---

## What you ask, and what it needs

> Harden the container image in this project.

1. the project's `Containerfile` or `Dockerfile`
2. the base images and the target registry
3. whether the project **publishes** the image as a release artifact

Publishing adds an SBOM release asset and signing, delegated to `wrapup-sprint`.

---

## "It looks fine at a glance"

The recurring pattern: a `-slim` base on a **mutable tag**, **no `USER`**, and a build-time download with **no checksum**.

It happens despite otherwise good habits: `--no-install-recommends`, a `HEALTHCHECK`, an ignore file.

It fails the three load-bearing checks: digest pinning, non-root, and artifact integrity.

---

## Do not triage with grep alone

The skill's triage greps explore. They are unreliable in both directions:

- the `FROM` pattern flags a **correctly pinned** `FROM node:22@sha256:… AS build`, because the last colon is the one inside `sha256:`
- it **misses** `FROM ubuntu`, which has no colon at all

The gating form is `scripts/check-containerfile.sh`.

---

## Pin the base by digest

Pin every `FROM` to the base's **multi-arch OCI index digest**. Keep the tag for readability.

```dockerfile
# To bump: skopeo inspect --raw docker://IMAGE:TAG | sha256sum
FROM image:tag@sha256:<64 hex digest>
```

Confirm you pinned the **index**, not a per-architecture manifest: `skopeo inspect --raw` must report `application/vnd.oci.image.index.v1+json`.

---

## Minimal base, multi-stage build

Keep the build toolchain out of the shipped image. Two ways:

- **Two stages**: build in one, then copy into a distroless runtime.
- **One stage** when you must patch libraries in place: purge the toolchain in the **same `RUN` layer**, with `--no-install-recommends` and apt-cache cleanup.

---

## Run as non-root

Drop privileges with a `USER` before `CMD`. Distroless images ship a non-root uid, 65532, you can switch to directly.

**Context matters.** Some official bases legitimately start as root and drop to a service user in their entrypoint. A "runs as root" finding there needs context, not a blind `USER` that breaks the entrypoint.

Document that exception in an ADR.

---

## Verify fetched artifacts

Anything downloaded at build time is attack surface.

- **Binaries and packages**: verify a sha256 checksum, **per architecture**, before installing.
- **Source builds**: clone a pinned git **tag**, not a branch.
- **Language dependencies**: install from a committed lockfile.

Never `curl … | sh` an installer. Never fetch a binary or a model with no checksum gate.

---

## Ignore file, and lint

- **`.dockerignore`** (or `.containerignore`) keeps `.git`, `.github`, `.env`, `CLAUDE.local.md` and tests out of the build context.
- **hadolint** lints the Dockerfile and **shellcheck** the build scripts, in the pre-push hook **and** in CI.
- Prefer **inline, justified waivers** over a blanket config: each says why, on the line it applies to.

---

## Scan: grype and an SBOM

Export the image to an archive so both tools run **daemonless**, then scan for known CVEs and generate SBOMs in SPDX and CycloneDX.

A committed `.grype.yaml` fails only on **fixable** High and Critical findings. That is a defensible anti-alert-fatigue gate, and a finding resurfaces when a fix ships.

Run it in CI on every image build, plus a weekly re-scan of the pinned image as a drift backstop.

---

## Health, and automatic bumps

- **`HEALTHCHECK`**: in a distroless image there is no shell, so probe with the runtime. Podman's default OCI image format drops it, so carry a duplicate in `compose.yaml`.
- **Dependabot**: a `docker` ecosystem opens weekly digest-bump pull requests, each validated by the scan job.

---

## Publishing, and the ADR

For an image you publish, attach the SBOM as a release asset and sign the image with cosign, keyless. `wrapup-sprint`'s release step does this.

Record the container-security decisions in an ADR: which checks run, why the grype policy is what it is, and any documented exception, such as a base-digest pin or a `gosu` drop from root.

---

## The check

`scripts/check-containerfile.sh`, run from the repository root. **0**: every check passed. **1**: at least one failed. **2**: no Containerfile found, so nothing was checked.

**Per file**, it fails on:
- a `FROM` without `@sha256:<64 hex>` (`scratch` and earlier stages are exempt)
- a final stage with no `USER`, or one ending as root
- `curl | sh` and its variants
- a download with no checksum or signature check in the same `RUN`
- `apt-get install` without `--no-install-recommends`

---

## Per repository, and declared exceptions

It also fails when the repository has no ignore file excluding `.git` and `.env`, no hadolint, no `.grype.yaml`, grype in no CI file, or a Dependabot config with no `docker` ecosystem.

A legitimate exception is **declared in a comment** and reported, not failed:

- `# root-ok: <reason>`
- `# unverified-ok: <reason>`

The reason belongs in the ADR.

---

## What the check does not cover

- that a digest is the multi-arch **index** and not a per-arch manifest, which needs the registry
- that the scan or the SBOM actually **ran**
- the `HEALTHCHECK`
- what an `ENTRYPOINT` does once the container starts

The skill says it is not yet run in CI or as a hook.

---

## Takeaways

- **Pin by digest**, to the multi-arch index.
- **Verify** every fetch, and never pipe a download into a shell.
- **Drop privileges**, and document the exception when a base needs root.
- **Scan on every build**, and fail only on what is fixable.
- **Declare an exception** in a comment and an ADR, not by silence.

<span class="small">Source: the `setup-container-security` skill in project-orchestration-skills.</span>

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

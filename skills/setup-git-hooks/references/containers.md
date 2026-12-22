---
last-reviewed: 2026-12-22
sources:
  - https://github.com/hadolint/hadolint
  - https://github.com/anchore/grype
  - https://github.com/opencontainers/image-spec
---

# Containers Quality Reference

A container image is not a language, so the six headings that every reference carries are read as follows: the *floor and build version* is the base image; *formatting* is what `hadolint` lints; the *audit* is a scan of the built image; the *lockfile* is the digest in `FROM`; the *hooks* and the *CI job* are the same as for any ecosystem. How to harden the image itself (non-root user, verified downloads, healthchecks, signing) is in `setup-container-security` and is not repeated here.

Written 2026-12-22 and measured that day on macOS (arm64) with podman 6.1.4, hadolint 2.17.0 (run from its published image), grype 0.124.0, lefthook 2.3.3 and prek 0.6.2. Nothing here ran on a CI runner or on Linux.

## Toolchain floor and build version

The base image is both: the `FROM` line names it, and its digest is what you built and tested against. Pin it by digest, as `check-containerfile.sh` requires.

**The digest you are shown may cover one architecture only.** After `podman pull` of `ghcr.io/hadolint/hadolint:v2.17.0` on an arm64 Mac, `podman image inspect` listed `sha256:a952eb0e…`. The registry said that digest is a single arm64 image manifest (`application/vnd.oci.image.manifest.v1+json`); the multi-architecture index, for amd64 and arm64, is `sha256:fcfb13bc…` (`application/vnd.oci.image.index.v1+json`). Pinning the first would have broken the same pin on an amd64 runner. Read the index digest from the registry. On `ghcr.io` this worked, with an anonymous pull token:

```bash
TOK=$(curl -sS "https://ghcr.io/token?scope=repository:OWNER/IMAGE:pull" | jq -r .token)
curl -sSI -H "Authorization: Bearer $TOK" \
  -H 'Accept: application/vnd.oci.image.index.v1+json' \
  https://ghcr.io/v2/OWNER/IMAGE/manifests/TAG | grep -i docker-content-digest
```

`check-containerfile.sh` says in its own header that it does not check this. Other registries use other token endpoints, and that was not measured.

## Formatting and `.editorconfig`

No formatter for Containerfiles was tried. `hadolint` lints and does not rewrite, so there is nothing to add to `.editorconfig` for it.

Run `hadolint` from its image, so that nothing is installed on the host (MacPorts' `hadolint` port did not build here). The image has **no shell**, so there is nothing to `sh -c` into; it reads a file from a mount, or stdin. Pin the **index** digest:

```bash
H=ghcr.io/hadolint/hadolint@sha256:fcfb13bca1f605f3eb57d6afe57feb3451d1d4cbdfee1d3bdeeb3e7275b0f569   # v2.17.0
podman run --rm -v "$PWD:/work:ro" -w /work "$H" hadolint --failure-threshold warning Containerfile
```

Measured:

- **The default threshold is `info`.** A file with only an info note (`DL3066`, a non-numeric `USER`) exited 1. `--failure-threshold warning` exited 0 on it, `error` exited 0 on a file with warnings and infos, and `--no-fail` always exits 0. Choose the threshold on purpose.
- **The mount must be an absolute path.** `-v .:/work:ro` gave `hadolint` an empty `/work` (`Containerfile: does not exist`), so the hook failed without ever reading the file. That looks like a lint failure and is not one. Use `"$PWD:/work:ro"` from a shell.
- **File names do not matter to `hadolint`.** `Containerfile`, `Dockerfile`, `a.Containerfile` and a file in a subdirectory were all linted when named.
- **An inline waiver works and is rule-specific.** `# hadolint ignore=DL3018` above the `RUN` took the exit from 1 to 0; `ignore=DL3008` there did not.

## Dependency audit

Tool: `grype`, on the built image exported without a daemon: `podman save --format oci-archive -o img.tar "$IMAGE"` then `grype oci-archive:img.tar`. The policy is the `.grype.yaml` in `setup-container-security` Step 8, which fails only on a **fixable** High or Critical finding.

Measured with grype 0.124.0 on three images built that day from Alpine bases:

| Image | Result |
|---|---|
| `alpine:3.14` (end of life) | 161 matches, 18 of them Critical and 70 High, **all with fix-state `unknown` or empty**. With the policy: `No vulnerabilities found`, exit **0** |
| `alpine:3.23`, `apk add curl` | 48 matches; 43 with a fix, 34 of them High or Critical (`libcrypto3` 3.5.9-r0, fixed in 3.5.9-r1 and 3.5.10-r0, and `busybox`). The registry image dated from 2026-11-05. With the policy: exit **2** |
| `alpine:3.23`, `apk upgrade --no-cache && apk add --no-cache curl` | exit **0** |

Without a policy or `--fail-on`, grype exited 0 on the old image despite 161 matches; `--fail-on high` made it exit 2. **A fixable-only policy passes an unmaintained base**, because an end-of-life distribution has no fix data and the policy ignores exactly that. What grype did say, on **stderr**, was `19 packages from EOL distro "alpine 3.14.10" - vulnerability data may be incomplete or outdated`. It has no option to fail on that, and `-q` hides it. So run it without `-q` and match the line:

```bash
out=$(grype oci-archive:img.tar 2>&1 >/dev/null); grype oci-archive:img.tar >/dev/null 2>&1; rc=$?
echo "$out" | grep -q 'EOL distro' && { echo "base image is end of life"; exit 1; }
exit "$rc"
```

Run as written on the three images, with the policy file in the working directory, it exited 1 (end of life), 2 (stale base) and 0 (upgraded). It scans twice; capture one run if that matters. A new image tag is stale within weeks, so run the scan on a schedule as well as on a change.

## Lockfile and frozen install

The lock is the digest in `FROM`; there is no resolver to freeze. `check-containerfile.sh` fails a `FROM` without a 64-hex digest. For package installs *inside* the image, `check-hygiene.sh` already scans `Containerfile*` and `Dockerfile*` for unfrozen installs (see `python.md` for `uv sync --frozen` and the lock check it asks for).

## Hook configuration

### lefthook

The example in `setup-container-security` Step 7 used `glob: "Dockerfile*"`, and that glob **matches nothing when the file is named `Containerfile`**, the name this plugin prefers: lefthook printed `lint-dockerfile · no matching files`, exited 0, and the push went through with a faulty file. Renamed to `Dockerfile`, the same configuration refused the push. Find the files in a script instead, and put it under `scripts:`, as pre-push gates should be (see "pre-push gates belong in `scripts:`" above):

```yaml
# .lefthook.yml
pre-push:
  scripts:
    "hadolint.sh":
      runner: bash
```

```bash
#!/usr/bin/env bash
# .lefthook/pre-push/hadolint.sh: lint every tracked container file. A missing or unreachable podman fails the push.
set -eu
H=ghcr.io/hadolint/hadolint@sha256:fcfb13bca1f605f3eb57d6afe57feb3451d1d4cbdfee1d3bdeeb3e7275b0f569   # v2.17.0, the index digest
files=$(git ls-files | grep -E '(^|/)(Containerfile|Dockerfile)[^/]*$|\.(Containerfile|Dockerfile)$' || true)
[ -n "$files" ] || exit 0
# shellcheck disable=SC2086  # one argument per file; the names have no spaces
podman run --rm -v "$PWD:/work:ro" -w /work "$H" hadolint --failure-threshold warning $files
```

Measured with lefthook 2.3.3 on real pushes to a bare remote: a faulty `Containerfile`, a faulty `Dockerfile` and a faulty `deploy/web.Containerfile` were each refused (exit 1, remote unchanged); a clean file passed; with `CONTAINER_HOST` pointing at nothing, the push was refused with podman's exit **125**, so an absent runtime blocks and does not skip. With no container file the script exits 0, which is right only for a project that has none. The first run pulls the image, so it needs the network once.

### pre-commit framework

This is also the configuration for prek, the preferred runner (see `python.md`, *prek*).

```yaml
# .pre-commit-config.yaml
repos:
  - repo: local
    hooks:
      - id: hadolint
        name: hadolint (container image)
        entry: bash -c 'podman run --rm -v "$PWD:/work:ro" -w /work ghcr.io/hadolint/hadolint@sha256:fcfb13bca1f605f3eb57d6afe57feb3451d1d4cbdfee1d3bdeeb3e7275b0f569 hadolint --failure-threshold warning "$@"' hadolint
        language: system
        types: [dockerfile]
        stages: [pre-push]
```

`types: [dockerfile]` matched all eight names tried (`Containerfile`, `Dockerfile`, `Dockerfile.dev`, `Containerfile.prod`, `a.Containerfile`, `b.Dockerfile`, `deploy/Dockerfile` and `deploy/web.Containerfile`) and not a `.md` file, so no regex is needed. prek's `entry` has no shell, which is why the command goes through `bash -c` and `$PWD` can expand. Measured with prek 0.6.2: a faulty `Containerfile` refused the push, a clean one passed, and an unreachable podman refused it with `Cannot connect to Podman`.

**On a runner.** The hooks did not run on a runner; the CI job below did.

## CI audit job

The workflow ran on a GitHub-hosted `ubuntu-latest` runner on 2026-12-22 (podman 5.7.0 was already installed). It was green on a clean project and red on each of two planted faults: an end-of-life base (`alpine:3.14`) at the end-of-life check (exit 1, "base image is end of life"), and an untagged base at hadolint (`DL3006`, exit 1). The whole job took 115 s. `<sha>` is the commit of the tag in the comment, which `harden-github-actions` pins; the `grype` version and checksum are `0.124.0` for Linux amd64, copied from its published `checksums.txt` and checked against the downloaded archive, so change both together. `--failure-threshold warning` is a choice: hadolint's default is `info`.

```yaml
  scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7.0.1
      - name: hadolint, from its image pinned by the index digest
        run: podman run --rm -v "$PWD:/work:ro" -w /work ghcr.io/hadolint/hadolint@sha256:fcfb13bca1f605f3eb57d6afe57feb3451d1d4cbdfee1d3bdeeb3e7275b0f569 hadolint --failure-threshold warning Containerfile
      - run: podman build -f Containerfile -t img .
      - run: podman save --format oci-archive -o img.tar img
      - name: Install grype 0.124.0, pinned and checksum-verified
        run: |
          set -eu
          curl -sSfL -o /tmp/grype.tgz "https://github.com/anchore/grype/releases/download/v0.124.0/grype_0.124.0_linux_amd64.tar.gz"
          echo "eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe  /tmp/grype.tgz" | sha256sum -c -
          sudo tar -xzf /tmp/grype.tgz -C /usr/local/bin grype
      - name: Scan, and fail on an end-of-life base
        run: |
          out=$(grype oci-archive:img.tar 2>&1 >/dev/null); grype oci-archive:img.tar >/dev/null 2>&1 || rc=$?
          echo "$out" | grep -q 'EOL distro' && { echo "base image is end of life"; exit 1; }
          exit "${rc:-0}"
```

Run it on a schedule too: a clean scan today says nothing about next month.

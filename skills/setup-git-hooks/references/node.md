---
last-reviewed: 2026-12-07
sources:
  - https://nodejs.org/dist/index.json
  - https://github.com/pre-commit/pre-commit-hooks
  - https://github.com/gitleaks/gitleaks
  - https://github.com/actions/checkout
  - https://github.com/actions/setup-node
---

# Node Quality Reference

Moved out of `SKILL.md` on 2026-12-07: the floor row, the lockfile row and the `.editorconfig` section that covers `js`/`ts`, text unchanged. The audit, hook and CI sections are new: `SKILL.md` had no Node row in its audit table and no Node hook or CI configuration. Everything new was run on 2026-12-07 in scratch projects with npm 11.21.2 on Node 24.22.3, prettier 3.10.2, eslint 10.16.0, lefthook 2.2.4 and pre-commit 4.7.0. Run: `npm ci` without a lockfile and out of sync, `npm audit` on `minimist@1.2.0` and on `left-pad@1.3.0`, `npm audit` with an unreachable registry, `engines.node` with and without `engine-strict`, `lefthook validate` and `lefthook run` of both hook stages against bad and good input, `pre-commit run` of both stages, and prettier reading `.editorconfig`. Not run: `yarn`, `pnpm` and `bun` equivalents, TypeScript projects (`typescript-eslint`, `tsc --noEmit`), a monorepo or `workspaces` and `npm audit signatures` on a project with a private registry. The CI job, Node 26 and the `gitleaks` command under lefthook have run on a runner since (see Hook configuration and CI audit job).

## Toolchain floor and build version

The floor is `engines.node` in `package.json`; the build version is `node-version:` in CI.

**`engines.node` is advisory by default.** With `"engines": {"node": ">=99"}` on Node 24.22.3, `npm install` and
`npm ci` both exit **0** and print an `EBADENGINE` warning for the project's own package. Adding
`--engine-strict` (or `engine-strict=true` in `.npmrc`) makes them exit **1** with `EBADENGINE Unsupported engine`.
A floor that is only a warning in CI is not a gate: set `engine-strict=true` in a committed `.npmrc`, or let the
floor job (the oldest supported Node) prove it.

## Formatting and `.editorconfig`

The shared `.editorconfig` template covers JavaScript and TypeScript: `[*.{ex,exs,js,ts,jsx,tsx,yaml,yml,json,md}]`
sets two-space indents, and `[*.{ex,exs,py,js,ts}]` sets a 120-column limit. The section stays in the shared
template (SKILL.md, Step 1); there is no Node-only section to add.

prettier reads `.editorconfig` (`indent_style`, `indent_size`, `max_line_length`, `end_of_line`), so one file serves
the editor and the formatter. Measured with prettier 3.10.2: a line of over 100 columns passes `prettier --check` with
`max_line_length = 120` in `.editorconfig`, and fails the same check with `--no-editorconfig`.

## Dependency audit

| Tool | Checks | Prerequisite |
|------|--------|--------------|
| `npm audit --audit-level=high` | Known vulnerabilities in the dependency tree recorded in `package-lock.json`, from the registry's advisory database | a committed `package-lock.json`; network access to the registry |
| `npm audit signatures` | Registry signatures (and provenance attestations, where published) of installed packages | an installed `node_modules` (run `npm ci` first) |

Measured with npm 11.21.2, 2026-12-07:

- **Exit 1 is a finding, and also a failure to ask.** `npm audit --audit-level=high` exits **1** on a project
  depending on `minimist@1.2.0` (1 critical) and **0** ("found 0 vulnerabilities") on one depending on `left-pad@1.3.0`.
  Pointed at an unreachable registry it also exits **1**, with `audit endpoint returned an error`. A gate that
  reads only the exit code cannot tell a vulnerable tree from an offline runner; read the message, or accept that
  a red audit job is to be looked at.
- **No lockfile, no audit.** Without `package-lock.json`, `npm audit` exits 1 with `This command requires an
  existing lockfile`. It audits the lock, not the ranges in `package.json`.
- `--audit-level=high` is the threshold used in every run here. The other levels, `--omit=dev` and `npm audit fix`
  were **not** run.
- `npm audit signatures` printed `82 packages have verified registry signatures` and exited 0 on a clean install.
  Whether it exits non-zero on a missing or invalid signature was **not** run.

## Lockfile and frozen install

| Ecosystem | Lockfile (commit it) | Frozen/locked install (CI + containers) |
|-----------|----------------------|------------------------------------------|
| Node | `package-lock.json` | `npm ci` |

Measured with npm 11.21.2, 2026-12-07:

- With no `package-lock.json`, `npm ci` exits **1**: `EUSAGE`, "can only install with an existing package-lock.json".
- With a dependency added to `package.json` and not to the lock, `npm ci` exits **1**: `EUSAGE`, "`package.json` and
  `package-lock.json` ... are in sync", `Missing: left-pad@1.3.0 from lock file`. Plain `npm install` would have
  rewritten the lock and exited 0, which is the unfrozen install.
- `npm ci --dry-run` makes the same two checks (exit 1 on a missing lock, 1 on drift, 0 in sync) and installs
  nothing, so a hook can use it without touching `node_modules`.

## Hook configuration

prettier and eslint are not part of npm: they must be `devDependencies`, and the hooks run them with
`npx --no-install`, which does not download a package that is absent. The eslint 10.16.0 test used a flat
`eslint.config.js`, `js.configs.recommended` from `@eslint/js` plus `globals.node`. Neither tool is required: replace the two commands
with the project's own, or drop them and keep `npm test` and `npm audit`.

### lefthook

```yaml
# .lefthook.yml
pre-commit:
  parallel: true
  commands:
    gitleaks:
      run: gitleaks protect --staged --verbose
    prettier:
      glob: "*.{js,mjs,cjs,ts,jsx,tsx,json,yaml,yml,md}"
      run: npx --no-install prettier --check {staged_files}
    eslint:
      glob: "*.{js,mjs,cjs,ts,jsx,tsx}"
      run: npx --no-install eslint {staged_files}

pre-push:
  parallel: true
  # SINGLE-REMOTE SHAPE. With more than one remote, move these into `scripts:` —
  # `commands:` are skipped on every remote after the first. See "pre-push gates
  # belong in scripts:, not commands:" above.
  commands:
    test:
      run: npm test
    lockfile:
      run: npm ci --dry-run
    audit:
      run: npm audit --audit-level=high
```

`lefthook validate` accepts it, and rejects a misspelt `comands:` key (exit 1) and a YAML syntax error (exit 1).
`lefthook run pre-commit` exited 1 on a staged file prettier and eslint both reject, and 0 on a clean one;
`lefthook run pre-push` exited 1 on a tree with `minimist@1.2.0` (audit) and on a `package.json` ahead of its lock
(lockfile), and 0 on a clean tree. Add the eslint config before the hook; a project with none was not run.

Dprint, which the Elixir and Go examples use for Markdown, is not repeated here: prettier already covers `*.md`
above. A project that uses dprint for everything else keeps it and drops `md` from the prettier glob.

### pre-commit framework

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v6.0.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-json
      - id: check-merge-conflict
      - id: detect-private-key

  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.30.1
    hooks:
      - id: gitleaks

  - repo: local
    hooks:
      - id: prettier
        name: prettier
        entry: npx --no-install prettier --check
        language: system
        files: \.(js|mjs|cjs|ts|jsx|tsx|json|ya?ml|md)$

      - id: eslint
        name: eslint
        entry: npx --no-install eslint
        language: system
        files: \.(js|mjs|cjs|ts|jsx|tsx)$

      - id: npm-test
        name: npm test
        entry: npm test
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: npm-lockfile
        name: npm ci --dry-run
        entry: npm ci --dry-run
        language: system
        pass_filenames: false
        stages: [pre-push]

      - id: npm-audit
        name: npm audit
        entry: npm audit --audit-level=high
        language: system
        pass_filenames: false
        stages: [pre-push]
```

`pre-commit validate-config` accepts it. Both `rev:` values were the newest tags on 2026-12-07 (`git ls-remote
--tags`), and every hook id above resolved when `pre-commit run` cloned them. `pre-commit run --all-files` and
`--hook-stage pre-push` ran: prettier failed on two unformatted files, and the `npm audit` hook went from Passed to
**Failed** once `minimist@1.2.0` was added. `end-of-file-fixer` also **rewrites** the files it fails on (it
reported `Fixing package.json`), so a first run in a dirty tree changes the working tree.

**Both configurations on a runner.** They ran on `ubuntu-latest` on 2026-12-08 (lefthook 2.3.2, pre-commit 4.7.0, gitleaks 8.30.1, dprint 0.66.2), on a small project with Node 26: both stages passed on the clean tree, and a planted format fault failed the pre-commit stage, a failing test failed the pre-push stage and a staged fake token failed `gitleaks`. No fault was planted for `eslint`, `npm ci --dry-run` or `npm audit` in this run. The project's files were prettier-formatted first: the `prettier` hook covers JSON, YAML and Markdown too, so an existing project fails until `prettier --write .` has run once.

## CI audit job

The job installs from the lockfile, then audits, with the **build** Node, not the floor:

```yaml
# .github/workflows/ci.yml (excerpt)
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # v7
      - uses: actions/setup-node@<sha> # v7
        with: { node-version: "26" }   # the build line (LTS per nodejs.org on 2026-12-07); never the floor
      - run: npm ci
      - run: npm audit --audit-level=high
```

`npm ci` is first so the job fails on a missing or drifted lockfile before it audits. Add `npm audit signatures`
as a third step to check registry signatures. Resolve `<sha>` from the tag at the time of writing, and keep the
`# vX` comment: the tags `v7` of both actions existed on 2026-12-07 (`git ls-remote --tags`). The job ran on `ubuntu-latest` that day: green on a clean
lockfile, and red (exit 1, one critical advisory) with `minimist` 1.2.0 planted.

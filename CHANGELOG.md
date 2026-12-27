# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
During development the patch level is bumped per change (`0.1.x`).

## [Unreleased]

## [0.1.61] - 2026-12-27

### Fixed

- **`check-containerfile.sh` no longer passes a hadolint hook that skips the container files.** It decided that hadolint
  was wired by grepping for the word in a hook or CI file, so the `glob: "Dockerfile*"` example that `setup-container-security`
  used to carry (it matches nothing for a file named `Containerfile`, so lefthook printed "no matching files", exited 0 and
  the push went through) passed it, as did a mention in a comment. It now ignores comments, reads the `glob:` of a lefthook
  hook and the `files:` regex of a pre-commit hook that names hadolint, and fails when either matches none of the container
  files present, even when a CI file also names hadolint. A `glob:` is read the way lefthook 2.3.3 reads it, measured
  rather than assumed: it is matched against the whole path, so `Dockerfile*` skips `docker/Dockerfile`; `*` crosses `/`;
  `**/` demands a directory, so `**/Containerfile*` skips a root `Containerfile`; a comma means "or" only inside braces;
  and `glob_matcher: doublestar` switches to the usual rules. A lefthook script under `.lefthook/` must name `Containerfile`
  or `Dockerfile` for each kind of file present. `types: [dockerfile]` alone restricts nothing. 27 new test cases (44 to 71);
  five single-defect mutants of the glob matching each turn at least one case red, and this suite passes under the bash 3.2
  and BSD tools macOS ships. The configurations in the containers reference pass. **A project that copied the old Step 7
  example now fails this check, which is the point; `references/containers.md` has the replacement.** Not checked: a hadolint
  named only in a CI file (its file arguments are not read), a hook's `root:` and `exclude:`, and a hook whose filter is none
  of those.

## [0.1.60] - 2026-12-22

### Changed

- `setup-git-hooks` references: the Swift, containers and prek CI jobs ran on a GitHub-hosted `ubuntu-latest` runner on 2026-12-22, each green on a clean project and red on a planted fault (a vulnerable `swift-nio-http2` pin, an end-of-life base, an untagged base, an unformatted file, a failing test). The Swift job is now two jobs, because the `swift` image has no `curl` and installing `grype` inside it failed with exit 127; it ran on Linux only, not macOS. Both container-related jobs gain a pinned, checksum-verified `grype` install, and the containers job gains the hadolint step. The prek job is new in `python.md`, and `pip-audit` as a prek hook, unmeasured before, passed on the runner.

## [0.1.59] - 2026-12-22

### Added

- `setup-git-hooks`: a **containers reference**, `references/containers.md`, measured on 2026-12-22 with podman 6.1.4,
  hadolint 2.17.0 (run from its published image, since the MacPorts port did not build), grype 0.124.0, lefthook and
  prek. It records: the digest `podman image inspect` shows can be one architecture's manifest, not the multi-arch
  index; `hadolint` has no shell in its image, defaults to failing on `info`, and a relative `-v .:/work` mount gave
  it an empty directory; `types: [dockerfile]` in prek matches `Containerfile` and the other names tried; an
  unreachable podman blocks a push (exit 125). The CI job was **not** run on a runner, and says so.
- `setup-container-security`: **two measured corrections.** Step 7's `glob: "Dockerfile*"` matches nothing for a file
  named `Containerfile`, so the lint was skipped and the push went through; the example is replaced by a pointer to a
  script that finds the files by name. Step 8's fixable-only policy reports an end-of-life base as clean
  (`alpine:3.14`: 161 matches, 18 Critical, exit 0); the step now says so, and the reference has a check that matches
  grype's stderr warning.
- `setup-git-hooks`: a **Swift reference**, `references/swift.md`, with the six required headings, measured on
  2026-12-22 with Swift 6.4.4 on macOS. Findings it records: `swift package init` writes the installed toolchain
  as the floor; `swift format` (the toolchain's own) and SwiftFormat reject each other's output and neither
  reads `.editorconfig`; `swift format lint` exits 0 on findings without `--strict`; SwiftLint contradicts
  `swift format` on trailing commas; a plain `swift build` rewrites a stale `Package.resolved` while
  `--force-resolved-versions` and `--disable-automatic-resolution` exit 1; `grype dir:. --fail-on medium` catches a
  vulnerable pin (rated Medium, so `--fail-on high` passes it) but finds nothing, with exit 0, when
  `Package.resolved` is not committed. lefthook and prek configurations were run on real commits and pushes. The CI
  job was **not** run on a runner, and says so. `setup-adrs` gains a Swift block.

### Changed

- `setup-git-hooks`: **prek is the preferred hook manager for a Python project**, and for any project that already has a
  `.pre-commit-config.yaml`; lefthook stays preferred for everything else, and `pre-commit` stays valid. prek
  reads the same file, so the five pre-commit blocks in the references did not change, and the three scripts that
  look for a hook configuration (`validate-quality-config`, `check-bootstrap`, `check-containerfile`) need nothing
  new. `references/python.md` gains a *prek* section of measurements from 2026-12-22 on prek 0.5.10 and 0.6.2
  (a planted format fault, a fabricated token, a failing test at pre-push and a missing tool each stopped the
  stage; `core.hooksPath` is refused by `pre-commit` and handled by prek) and a list of what was **not** measured,
  among them git older than 2.54 under prek 0.6.2, `prek.toml`, workspace mode and a CI job. The MacPorts `prek`
  port carried 0.5.10 while 0.6.2 was current, so the install step uses `uv tool install prek==0.6.2`.

- Docs: the decks' diagrams now take throughline's Pele theme, `theme/pele/throughline-dark.css`, which
  `build.mjs` inlines into each deck and selects with a class on each diagram. Until now each of the 13 decks mapped
  eight of Pele's variables onto the slide theme by hand, and left the font unset: diagram text was drawn in the
  browser's generic `sans-serif` beside slide text in IBM Plex Sans. It is now IBM Plex Sans, measured in all 13
  decks; the colours were already throughline's and are unchanged. The theme README records both copies against
  throughline `v0.1.5`, whose `dist/marp` file is byte-identical to `v0.1.4`'s, and `tests/theme.test.sh` checks every
  file it records, and fails on a file in `theme/` that it does not.
- Docs: the decks' `throughline-dark` theme is refreshed to throughline v0.1.4. The copy was v0.1.2's file, and named
  no version, so nothing could say it was behind. The one change is to inverted slides, which now take every colour from
  the light theme: inline code on one measured 1.2:1. None of the decks' inverted slides holds code or a table, so
  none showed it. `docs/presentation/theme/README.md` now records the tag and the file's SHA-256, and
  `tests/theme.test.sh` checks the copy against both, and against later throughline tags when `THROUGHLINE` is set.

## [0.1.58] - 2026-12-14

### Changed

- **`check-hygiene.sh` can now fail a project that passed before.** `uv sync --frozen` passes only when a CI file or
  Containerfile also checks the lock (`uv lock --check`, `--locked`, or `UV_LOCKED`), because `--frozen` installs a stale
  lock without saying so. Fix: add a `uv lock --check` step to CI.

## [0.1.57] - 2026-12-08

### Changed

- The hook configurations in the five references were run on GitHub-hosted runners (2026-12-08): lefthook for all five and the pre-commit framework for Elixir, Rust, Python and Node passed both stages on a clean project and rejected a format fault, a failing test and a staged secret. Each reference records it and names the checks no fault was planted for, and the "not run" statements the run made out of date are corrected. The Node reference notes that `prettier` covers JSON, YAML and Markdown, so an existing project needs one `prettier --write .`.
- `setup-git-hooks`: the hook configurations that run `dprint check` (Elixir, Go, Python and the multi-language block) now say that a `dprint.json` is required. Without one `dprint check` exits 11, so a copied configuration blocked every commit staging a Markdown file.
- Docs: the QA-configuration presentation gains a slide on the per-ecosystem reference files (what each holds, what to ask, what to do for a stack with none, and the 182-day freshness gate). Nothing else in `docs/` described the old inline layout, so no other page changed.
- The CI `audit` jobs in the Go, Elixir, Rust, Python and Node references were run on GitHub-hosted `ubuntu-latest` runners (2026-12-07): each is green on a clean project and red on a planted known-vulnerable dependency, failing at its audit step (Go exit 3, the others exit 1). The references say so, in place of "not run".
- Python reference: `astral-sh/setup-uv` has no floating `v10` tag, only `v10.x.y`, so the pin comment reads `# v10.4.2` and says why. Anyone following the old comment would look for a tag that does not exist.
- Rust reference: `cargo install cargo-audit` compiles from source and the job took about 5 minutes, against under a minute for the others. Go's `setup-go` line gains its `# v7` comment.

## [0.1.56] - 2026-12-07

### Changed

- `uv sync --frozen` no longer reads as the safe form. It installs the lock as it stands and exits 0 when `uv.lock` is out of date; `uv sync --locked` and `uv lock --check` exit 1. `check-hygiene.sh` still accepts either flag (behaviour unchanged), but its header, the `setup-git-hooks` text and the Python reference now say the difference, and the Python reference and the QA-configuration presentation lead with `--locked`. Anyone who copied `check-hygiene.sh` into a project has only a comment to copy again.

## [0.1.55] - 2026-12-07

### Changed

- `setup-adrs`: the per-ecosystem blocks keep the decisions an ADR records (test frameworks, BDD, mypy strict) and point to `setup-git-hooks` `references/<ecosystem>.md` for formatter, linter, audit and floor, instead of repeating those tools. A Node block is new, and the dependency-scanning line no longer lists tools.
- `validate-quality-config`: the "CI has a superset of the hooks" check recognised only Python and Elixir tools, so a Go, Rust or Node project with correct CI was reported as missing linting and tests. It now matches the commands in each reference's hook configuration, and skips the type-check line for Go and Rust, where the compiler does it.
- `setup-git-hooks`: the Rust, Python and Node facts moved out of `SKILL.md` into `references/rust.md`, `references/python.md` and `references/node.md`, with the same headings as the Go and Elixir files. The audit, lockfile and floor tables in `SKILL.md` became pointers. Rust, Python and Node had no pre-commit-framework configuration, CI audit job or `.editorconfig` guidance before (Node had no audit row at all); those are new, and each command in them was run.
- Python, found while moving it: `uv sync --frozen` does **not** fail when `uv.lock` is out of date (it exits 0 and installs from the stale lock); `uv sync --locked` and `uv lock --check` exit 1. Bare `pip-audit` audits the environment it is installed in, not the project, so the hooks now run `pip-audit .`. The `ruff-pre-commit` pin was v0.1.9 and the hook id `ruff` is a legacy alias of `ruff-check`; both updated (v0.17.6).
- `setup-git-hooks`: the Go and Elixir facts moved out of `SKILL.md` into `references/go.md` and `references/elixir.md`, one file per ecosystem with the same headings (toolchain floor, formatting, dependency audit, lockfile, hook configuration, CI audit job). `SKILL.md` keeps the principles and a table of ecosystems; Rust, Python and Node are still inline and move later. The Go text is unchanged.
- Elixir: `mix hex.audit` reports security advisories as well as retired packages (checked against Mix 1.20.2), so it no longer reads as retirement-only; `mix credo` and `mix dialyzer` are not part of Mix and need `credo` and `dialyxir` added first.
- The `pre-commit` framework configurations pin `pre-commit-hooks` v6.0.0 and `gitleaks` v8.30.1 (were v4.5.0 and v8.18.2); every hook id they use exists at those tags.

### Added

- `scripts/check-references.sh` and `tests/references.test.sh`: fail a reference file that is not linked from its `SKILL.md`, a link to a missing file, a file missing a heading, or a `last-reviewed` date that is missing, invalid, in the future or older than 182 days.

## [0.1.54] - 2026-12-07

### Added

- **Go tooling in `setup-git-hooks`.** The skill named Go in its floor table and nowhere else, although the
  other ecosystems had audit, lockfile and hook guidance. It now has, each checked on go1.27.4 with a planted
  fault: a `govulncheck` row (exit 3 on a finding, any other non-zero exit means it could not run, `-mode=binary`
  for artifacts, `-tags`); a `go.mod` + `go.sum` row (`go mod tidy -diff` exits 1 on drift, and `-mod=mod` is the
  unfrozen install: it let a build rewrite `go.mod`); a note that `go mod init` writes the whole toolchain
  version as the floor; a Go lefthook configuration, run as written, which fails on an unformatted staged file,
  on drift, on a vulnerable dependency and on a missing `govulncheck`; a Go `audit` job for Step 9; and an
  optional pin of the tool in `go.mod`, with what it costs. `staticcheck` and `golangci-lint` are optional, not
  recommended. `setup-adrs` and `wrapup-sprint` name the Go commands too.
- **`check-hygiene.sh` reads Go.** A `go.mod` with a `require` line needs a committed `go.sum` (a module that
  requires nothing has none), and `-mod=mod`, alone or in `GOFLAGS`, fails in CI files and Containerfiles. 11 new
  cases, each with its fault planted, on bash 5.3 and 3.2. The new check first repeated a mistake the script's own
  comment warns of: a pattern that begins with `-` was read by `grep` as an option, so it reported nothing; its
  test failed and the pattern is now passed with `-e`.

### Changed

- **Tutorial "Bootstrap your first project with your agent": revised after two more runs**, on 2026-12-04 with 0.1.53.
  Both wrote the check into the project as a third file, wrote no Development Practices section, and added a
  `Co-Authored-By:` trailer. In both the copy command was refused by the run's permissions and the agent got the
  script in another way, once without saying so. The page now has the reader compare the script with `cmp`.

### Fixed

- **A Go project got an `.editorconfig` that fought `gofmt`.** `setup-git-hooks` Step 1 set `indent_style = space`
  for every file and had no Go section, and `gofmt` indents with tabs (it lists a space-indented file as
  unformatted, checked on go1.27.4). An editor following the file would write what the project's own `gofmt` hook
  rejects. The template now has a `[*.go]` section with `indent_style = tab`, the Formatting Standards table says
  so, and `validate-quality-config.sh` fails a Go project whose last section matching `*.go` says
  `indent_style = space` (11 new cases, on bash 5.3 and 3.2; the previous template fails the new check, the new one
  passes). `validate-quality-config` Step 3 no longer expects spaces for Go.
- **A skill's shell snippets reached the agent with words from the request in place of `$1`, `$2`, `$3` and `$0`.**
  When a skill is invoked with arguments, Claude Code replaces those in the `SKILL.md` body with the arguments,
  counting from zero (measured 2026-12-07 with a scratch skill: invoked with `use lefthook now`, `"$1"` arrived as
  `"lefthook"` and `$0` as `use`; invoked with none, the body arrives untouched). It was found when an agent given
  `setup-git-hooks` received `command -v "project,"` in the `need.sh` example. Seven lines in `setup-git-hooks` were
  affected: the commit-message hook, `need.sh`, the line that sources it, the pinned-tool script and the pre-push
  remote check. They now read `${1}` and so on, the same to the shell, and `${N}` is left alone (checked by invoking
  the fixed skill with arguments and reading what it delivers). `tests/skill-params.test.sh` fails on any bare
  `$0`-`$9` in a `SKILL.md`, and is proven on planted cases; `project-maintenance-skills` `public-release` has one
  such line too, not fixed here.

## [0.1.53] - 2026-12-04

### Fixed

- **README: the Claude Code install command did not work.** It read `/plugin install github:jrjsmrtn/jrjsmrtn-skills`,
  which names the marketplace where a plugin is expected. Run in the shell as `claude plugin install …` it exits 1,
  "not found in any configured marketplace". The README now adds the marketplace and installs the plugin from it. Both
  new commands, taken from the README, installed the plugin into an empty profile (Claude Code 2.1.336). The `/plugin`
  form typed inside a session was not tried.
- **CONTRIBUTING: the local development command did not work either.** `/plugin install /path/to/…`, run as
  `claude plugin install <path>`, exits 1. It now says `claude --plugin-dir <clone>`, which in an empty profile listed
  a clone as loaded, including a skill added only to that working copy.

### Changed

- **`plan-sprint`: a fourth De-risk verdict, `none`, for a deliverable with no premise to test.** The skill said to "say so in
  a row" without saying what the row looks like, and `check-derisk.sh`'s "no rows" message suggested a `none: <reason>`
  row that the check itself rejected for having no verdict. The only form that passed was borrowing `viable`, which means
  the probe confirmed the premise. `none` is now a verdict: the reason goes in the Premise cell, the skill defines it,
  both plan templates list it, and the check's two messages name it. `none: <reason>` in a first cell is still not a
  verdict, and neither is `nonexistent` or `none yet`. The suite has 36 cases. Of the 10 real plans that have a De-risk
  section, the 5 that passed give identical output; the 5 that fail write De-risk as a bullet list, not a table, and
  fail as before with the reworded message.

## [0.1.52] - 2026-12-01

### Added

- **The first test suites for `check-dco.sh` and `check-derisk.sh`**, the last two shipped scripts without one, so every
  shipped script now has a suite wired into `tests/run.sh`:
  `tests/dco.test.sh` (25 cases) and `tests/derisk.test.sh` (26). Each plants one fault in a throwaway repository or plan
  and asserts the exit code and the message. Writing them found the two fixes below.

### Changed

- **`validate-quality-config.sh` accepts either hook manager.** It required `.pre-commit-config.yaml`, so a project that
  uses lefthook alone failed that line, although `setup-git-hooks` supports both. It now accepts `.pre-commit-config.yaml`
  or lefthook's `lefthook.{yml,yaml,json,toml}`, the same with a leading dot, or `.config/lefthook.yml`; the file it found
  is named in the report. `lefthook-local.*` does not count, being a personal override. The names are the ones lefthook
  2.2.4 loaded in a test; the test suite now has 35 cases. Of four real projects, two that use `.lefthook.yml` went
  from failing that line to passing the script.

### Fixed

- **`check-dco.sh`: `[bot]` anywhere in an author's address no longer exempts the commit from the sign-off match.** A commit
  whose author address merely contained `[bot]`, such as `eve+[bot]x@example.com`, passed with a sign-off by anyone. The
  exemption now matches the GitHub form the script's own comment describes, `…[bot]@users.noreply.github.com`; a bot
  still needs the trailer. The author address is whatever the committer set, so this guards against an accident more
  than a forgery. Real Dependabot commits in two repositories keep passing the exemption.
- **`check-derisk.sh`: a table separator with a trailing space, or a plan with Windows line endings, no longer fails.** The
  separator row was read as a data row and reported as "without a verdict", so a well-formed table failed, and with
  CRLF every row did. It now drops carriage returns and allows spaces after the separator. Output is unchanged on all
  80 real sprint plans.
- **`validate-quality-config.sh` no longer fails every project without a `go.mod`, and its header says what it does.** The
  line that reads the Go floor ended the script under `set -e` when there was no `go.mod`, so a non-Go project exited
  1 after the file checks with no `Errors:` line and no verdict, even with every file present. Found by running it on
  four projects: two of them, both non-Go, hit it. It now reports and exits as the header says. The header was
  three lines and now gives the usage, the exit codes, the three groups of checks and what is left out. The script's
  first test suite, `tests/validate-quality-config.test.sh`, plants each fault: 21 cases, and 10 of them fail on the old
  script.
- **`bootstrap-project`: the generated CLAUDE.md no longer ends up with an unrunnable check command.** In a real headless
  run at t0 the copy of `check-bootstrap.sh` into the project was blocked, and the Quick Commands section was left
  holding `<project-orchestration-skills>/skills/bootstrap-project/scripts/check-bootstrap.sh`, a path no one can run. The
  skill now says what to write: `scripts/check-bootstrap.sh` once the copy exists, and nothing when it does not.
  `check-bootstrap.sh` also fails, at t0, on a command in a CLAUDE.md code fence that starts with a `<placeholder>/` path,
  and on one that names `scripts/check-bootstrap.sh` when the project lacks it. A `<owner>/<repo>` argument inside a
  command, and a placeholder in prose, are not flagged. Against the five projects with a registry and this repository,
  the new check changed no result.
- **`setup-git-hooks`: the check that a gate fails without its tool now proves what it claims.** The Validation block ran
  `PATH=/tmp/bare:/usr/bin:/bin lefthook run pre-push` without making `/tmp/bare`, so `lefthook` itself was off `PATH` and
  the run exited 127: non-zero, for the wrong reason. The skill's own section made the symlink but told the reader to
  look for "not found … BLOCKED", and the 127 failure prints `lefthook: command not found`, which also contains
  "not found". Both now assert exit 1 and the gate's own `BLOCKED` line, and say that 127 means lefthook was not
  found. It also notes that a repository with no commit fails earlier with `Not a valid object name HEAD`.
  Measured on lefthook 2.2.4 with a gate that needs `shellcheck`: the control passes, the old Validation line exits 127
  with no `BLOCKED` line, and the corrected block exits 1 with it.

## [0.1.51] - 2026-12-01

### Added

- **A documentation site, built and deployed by a `Pages` workflow.** `site/build.mjs` renders every page under `docs/`
  to HTML, with Mermaid blocks drawn by Pele, and builds the thirteen decks. It fails on a relative link or anchor
  that does not resolve, and links to files outside `docs/` point at the repository on GitHub. The workflow builds on
  every pull request that touches the docs and deploys from `main` only. Its actions are pinned to commit SHAs
  and it runs with read-only permissions, except the deploy job. `just site` runs the same build.
- **The `throughline-dark` Marp theme is now vendored** in `docs/presentation/theme/`, with a note on its Apache-2.0
  origin, so the decks build without the author's unpublished theme project. `THROUGHLINE=…` still selects another
  checkout's theme. The output with the vendored copy is byte-identical to the build from the checkout.
- Known, and left alone: `npm audit` reports `basic-ftp` through `marp-cli`'s browser downloader, which the HTML build does
  not run. The only offered fix downgrades `marp-cli` to 0.12.1.
- **`docs/presentation/hardening-github-actions.md`: an eleventh slide deck**, on the controls in `harden-github-actions`:
  pin every action, least-privilege tokens, verified installs, the one SLSA-generator exception, and the
  `check-action-pins.sh` check. It follows the skill.
- **`docs/presentation/architecture-as-code.md`: a twelfth slide deck**, on the C4 model and Structurizr DSL that
  `setup-architecture-as-code` scaffolds: the layout, the `just` recipes, and the loopback-only viewer. It follows the skill.
- **`docs/presentation/container-security.md`: a thirteenth slide deck**, on the controls in `setup-container-security`:
  digest-pinned bases, verified fetches, non-root runtime, scanning, and `check-containerfile.sh`. It follows the skill.
- **`bootstrap-project`: `scripts/check-audience-trace.sh`**, the check for what the skill said it did not do. It reads
  `docs/reference/audience-registry.md` and fails when a Gherkin scenario carries no `@audience:ID` or an unknown one,
  when a page in a Diátaxis quadrant has no `audience:` frontmatter or names an unknown ID, when an audience lacks an
  artifact its registry row names, or when an embedded image or video does not resolve or is neither under the generated
  directory nor marked `hand-made:`. Exit 2 means no registry, so nothing was checked. Inside a git repository it reads
  the Markdown git tracks or would add, so an ignored `deps/` is skipped; outside one it skips the usual dependency and
  build directories by name. It has a test suite, `tests/audience.test.sh`, in which each of the faults is planted
  and reported.

### Changed

- **The public changelog no longer names a private repository or cites numbered decision records** that live in the maintainer's own workspace. The entries now say what the rule is.
- **The README's install instructions for other agents are corrected, and opencode is listed.** The command now names
  the agent with `--agent`, because `gh skill install` run non-interactively defaults to GitHub Copilot, not the host
  it finds. The README now says the repository publishes tags but no GitHub Releases, so an unpinned install takes
  `main`, and shows how to pin a tag. It also notes that `--all` installs the deprecated `setup-pre-commit`.
  Checked by installing into a scratch repository with `--agent opencode` and listing what `opencode debug skill` loads.
- **`setup-git-hooks`: the quality-configuration page now names its audience when the project has a registry.** Step 0
  creates `docs/reference/quality-configuration.md`, which `check-audience-trace.sh` failed for lack of an `audience:`
  line in four of the five projects with a registry. When `docs/reference/audience-registry.md` exists, the skill now
  asks which audience the page serves and writes that ID as frontmatter; with no registry it writes none and invents
  no ID. Checked on a copy of one project's docs: the page's failure disappears with a valid ID and stays with an unknown one.

## [0.1.50] - 2026-11-30

### Added

- **`docs/presentation/README.md` is now a grouped index** of the ten decks, in a suggested reading order: start
  here, starting a project, quality, and day to day.
- **`docs/presentation/development-best-practices.md`: a tenth slide deck**, on the twelve practices in ADR-0002, how much of
  it to keep, and how the quality skills turn it into gates. It follows the `setup-adrs` skill.
- **`docs/presentation/decision-records.md`: a ninth slide deck**, on the foundational ADRs that `setup-adrs` writes, how
  other skills implement them, and what `check-adrs.sh` does and does not test. It follows the skill.
- **`docs/presentation/how-the-skills-fit-together.md`: an eighth slide deck**, an overview of the skills by moment in a
  project's life, why the hardening skills are forge-specific, and where the two plugins hand over.
- **`docs/presentation/spark-analysis.md`: a seventh slide deck**, on the SPARK analysis that `analyze-project` runs:
  the five phases, the Audience Registry, and the upstream-acceptance check. It follows the skill.
- **`docs/presentation/checks-that-fail-instead-of-instruct.md`: a sixth slide deck**, on why the skills ship checks and
  how a check is proved capable of failing. It follows the two explanation pages on the idea.
- **`docs/presentation/scaffolding-qa-configuration.md`: a fifth slide deck**, on how `setup-git-hooks` and
  `validate-quality-config` scaffold a project's quality gates: two stages, one reference document, a gate that
  fails when its tool is missing, and the pin and hygiene checks.
- **`docs/presentation/scaffolding-with-bootstrap-project.md`: a fourth slide deck**, on asking an agent to bootstrap a project,
  what each tier scaffolds, and checking the result with `check-bootstrap.sh`. It follows the skill and the
  bootstrap tutorial, including the one real run's deviations.
- **`docs/presentation/exposure-axis.md`: a third slide deck**, on the distribution profile (Private, Public, and the
  `ships-artifacts` marker), what each adds, and why it is independent of the tier. Content follows `bootstrap-project`
  and what `check-bootstrap.sh` tests for a Public project.
- **`docs/presentation/project-tiers.md`: a second slide deck**, on the t0, t1 and t2 tiers, the promotion triggers, and the
  distribution profile as a separate setting. Content follows the `bootstrap-project` skill and the tiers explanation page.
- **A `justfile` and a "Running the Tests" section in `CONTRIBUTING.md`.** `just test`, `just setup`,
  `just reference` and `just deck` each run one command that works without `just`. The contributing guide
  now says how to run the suite, which it did not before.
  Both note that the recipes do not use `just`'s unstable `[cache]` attribute, so a test run is never skipped.
- **`docs/presentation/`: a first slide deck and its build script.** `context-management.md` shows how
  `CLAUDE.md`, the roadmap, the ADRs and the sprint plans and retrospectives keep a project's context across
  sessions. `build.mjs` renders the deck's Mermaid block with Pele and runs Marp; built HTML is git-ignored.
- **`docs/`: the first Diátaxis documentation**, starting with the explanation quadrant. Three pages: why the
  skills ship checks and not just instructions, how a check is built and proved, and how the skills fit together
  (including how this plugin and `project-maintenance-skills` divide the work). Each has a Mermaid diagram,
  validated with the Pele renderer and viewed before committing. `docs/README.md` is the landing page, and the main
  README links to it. Documentation only: no skill or script changed.
- `docs/explanation/why-projects-graduate-through-tiers.md`: why `bootstrap-project` sets a project up at t0, t1 or
  t2 and expects it to move up, and why the distribution profile is a separate axis from the tier. Two diagrams.
- `docs/explanation/why-hardening-is-forge-specific.md`: why the two hardening skills are tied to one forge each, how
  GitHub's and GitLab's risks differ in kind, and why Forgejo and Gitea Actions are not covered. One diagram.
- `tests/docs.test.sh`, run by `tests/run.sh`: checks that every relative link and `#anchor` in `docs/` and the README resolves, and that every `check-*.sh` and skill name in backticks exists. It plants one fault of each kind in a copy of the tree and asserts each is reported, and fails on an empty docs tree or one with no links. Test only: no skill or script changed.
- `tests/diagrams.test.sh`, run by `tests/run.sh`: renders every Mermaid diagram in `docs/` with Pele, pinned at 1.13.0 with an integrity hash in `tests/diagrams/package-lock.json`. It first proves the validator can fail (a malformed diagram exits 1, a file with no diagram exits 2). Setup once with `npm ci --ignore-scripts --prefix tests/diagrams`; without it the suite fails and says so, instead of skipping. Pele is not GitHub's renderer, so a pass means the diagram parses and lays out in Pele. Test only.
- `docs/reference/scripts.md`: the first reference page. It quotes the header comment of every shipped script verbatim (usage, exit codes, what is checked and what is left to you). It is generated by `tests/gen-script-reference.sh`, and `tests/reference.test.sh` fails when the committed page is not what the generator prints. That suite also proves it can fail: an edited header changes the output, and a script with no header or one that would break the code fence makes the generator refuse. Documentation and tests only.
- `docs/how-to/run-a-check-in-your-project.md`: the first how-to guide. Copy a skill's script into a project, run it from the repository root, read the exit code (2 is a failure, not a pass), and wire it into a hook or CI. The example output was captured from a real run of `check-adrs.sh` on a test project. Documentation only.
- `docs/tutorials/bootstrap-a-project-with-your-agent.md` and `docs/tutorials/how-a-check-works-by-hand.md`: the first two tutorials. The first is a worked example of asking an agent to bootstrap a t0 project and then checking its work, based on one real headless run of the skill on 2026-11-17 (it names where that run deviated: the script copy was blocked, and a placeholder path was left in `CLAUDE.md`). The second builds a tiny project by hand and runs `check-bootstrap.sh` against it, fixes what it names, and breaks it on purpose. The scripted output blocks in both were replayed and matched. Documentation only.
- `docs/how-to/make-a-check-run-before-every-push.md`: how to have your agent wire a check into a pre-push hook and confirm yourself that it blocks. Based on one real headless run of `setup-git-hooks` on 2026-11-17 and on commands replayed in a scratch project against a local remote. It states what the gate does not do: it reads the working tree and not the pushed commits, `--no-verify` skips it, and a fresh clone has no hook until `lefthook install`. It did not run a CI job and says so. Documentation only.
- `docs/how-to/fix-a-failing-check.md`: how to hand a failing check to your agent and confirm the project changed and the check did not. Based on one real headless run on 2026-11-17 against a scratch project that failed `check-hygiene.sh` three ways; the exit code, the diff and a `cmp` of the script against the shipped copy were replayed independently, and the `cmp` step was shown to catch a script replaced with `exit 0`. Documentation only.

### Changed

- **`wrapup-sprint` no longer cites a private ADR number.** Three places named an ADR that lives in the maintainer's own
  decision log and is not part of this repository. They now say what the rule is (a gate that fails, not a note), so a
  reader of the published skill is not sent to a record they cannot open.
- **`validate-quality-config` and `setup-git-hooks` give `just` recipes, not Makefile targets**, at the owner's
  request, following `setup-architecture-as-code`: `validate-quality-config`'s Integration section, and the
  `reuse-lint` example that calls `pinned-tool.sh`. Both recipes were run against stub scripts, passing and
  failing (`just` exits with the failing line's status), and the recipes in the skills were extracted and run
  again. `check-tool-pins.sh` still reads a `Makefile` as well as a `justfile`, since the projects it checks may
  use either.
- **`setup-architecture-as-code` ships `just` recipes, not Makefile targets**, at the owner's request:
  `validate-architecture`, `inspect-architecture`, `view-architecture`, `export-architecture` and
  `export-architecture-json`, in the project's `justfile`. `bootstrap-project`'s CLAUDE.md template points at
  `just validate-architecture`. Every recipe was run against a real model before it was written into the skill,
  and the template in the skill was then extracted and run again.

### Fixed

- **`view-architecture` exposed an unauthenticated viewer to the network, and showed no model.** It published
  `-p 8080:8080` and mounted the project root, `.git` and git-ignored files such as `CLAUDE.local.md` included;
  and with `STRUCTURIZR_WORKSPACE_PATH=architecture`, `structurizr/structurizr:2026.09.19`'s `local` still read
  the data directory's root, created a new `workspace.dsl` and served it empty. The recipe now listens on
  127.0.0.1 only, mounts `architecture/` as the data directory and `docs/` read-only where the docs symlink
  points, and the skill lists the viewer's state for `.gitignore`. Verified under Apple `container`: the page
  answers on loopback and not on the LAN address, and the viewer's `workspace.json` holds the model with its
  ADRs. Found in a project that had copied the recipe.
- The skill's Validation section promised `workspace.dsl: OK` from `validate`; it prints nothing of its own on
  success, so the section now gives the exit status to check.

## [0.1.49] - 2026-11-15

### Changed

- **`setup-adrs` no longer treats the third-party licensing record as a public-project concern.** The
  `LICENSING.md` and copyleft-floor guidance said it applied "when the project is distributed publicly", and
  the checklist item read "Public project that vendors/bundles/static-links third-party code", so an
  internal-only project was never prompted. The floor depends on how the artifact is distributed, and a project
  that is internal today can become redistributed or run as a service with no dependency change. The scope
  sentence and the checklist item now say so, and a new paragraph tells a proprietary or internal-only project
  to record the intended distribution mode and where "internal" ends (a subsidiary, a contractor, a customer's
  environment), and to state its own terms in place of an SPDX licence. It makes no claim about what counts as
  distribution. Wording only; no script changed, and `tests/run.sh` passes.

### Fixed

- **The test suites could run in the directory they were started from.** Each suite makes a scratch directory with
  `T=$(mktemp -d); cd "$T"` and then runs `git init`, `git commit`, `git reset --hard` and `git clean -fd` there.
  If `mktemp` printed nothing, `cd ""` succeeds under the macOS `/bin/bash` 3.2 (the suites' runner; bash 5 fails
  it), so they carried on in the invoking directory. A single `scratch` helper now exits unless `mktemp` succeeds
  and the directory exists. The same pattern in pm's release suite, run in a decoy repository with an empty
  `mktemp`, wrote its fixtures there and made a commit that swept in the uncommitted work; with the helper, all
  six suites that use it (adrs, bootstrap, containerfile, gitlab, hygiene, tool-pins) exit 1 and leave the decoy
  untouched, for an empty `mktemp`; two of them were also tried with a failing one.
- Ten `shellcheck` warnings in the test files (unguarded `cd`, an unused loop variable, an unquoted `$(...)`)
  are cleared; `shellcheck --severity=warning` now reports nothing on `tests/*.sh`. Notes remain, mostly the
  unquoted runner variable the suites rely on to run `"/bin/bash script"`.


## [0.1.48] - 2026-11-14

### Changed

- **The scripts under `skills/*/scripts/` pass `shellcheck` with no finding** (20 findings in five of them: one
  warning, the rest notes). `check-containerfile.sh` no longer sets `user_line`, which nothing read. In
  `check-adrs.sh` the ADR numbers are kept as a newline list instead of a space-separated one that was split by
  leaving it unquoted, and `ls | head -1` became a glob. `check-tool-pins.sh` no longer relies on word splitting
  for its version list. Five `A && B || C` chains became `if` / `else`, where `C` could have run when `B` failed.
  Three unquoted newline lists of file names (`$hooks`, `$ci`, `$seen`) stay unquoted on purpose, each with a
  `# shellcheck disable=SC2086` and its reason.
- Checked two ways: every suite passes, and the old and new `check-adrs.sh`, `check-containerfile.sh`,
  `check-bootstrap.sh` and `check-tool-pins.sh` give the same output and exit code on fifteen of the maintainer's
  own projects. The first version of the `check-adrs.sh` change quoted the old space-separated list and broke eleven
  cases; the suite caught it, and the fix is the newline list above.

### Added

- `tests/tool-pins.test.sh`: 16 cases for `check-tool-pins.sh`, which had none (exact and floating pins, differing
  versions, the `==`, `@v`, `:` and space forms, `uses:` lines, a dot in a tool name, exit 2 when nothing is found).

Not yet: `shellcheck` and `shfmt` are not in the hooks or in CI.

## [0.1.47] - 2026-11-14

### Fixed

- **`harden-github-actions`: `check-action-pins.sh` resolved the pin's comment through `commits/<comment>`, which
  answers for any ref.** A comment that repeated the pinned SHA, or named a branch, therefore resolved to itself
  and passed, so the check could not tell that the comment was not a tag (checked against `actions/checkout`: both
  `commits/<its own sha>` and `commits/main` return a SHA). It now resolves the comment as a **tag**
  (`git/ref/tags/<tag>`), follows an annotated tag to the commit it points at (up to five hops), and fails a
  comment that is a 40-hex SHA, is not a valid tag name (`..`, a leading `-` or `/`, `//`, a trailing `/`, a
  character outside `A-Za-z0-9._/+-`), or is not a tag in that repository. Run on real workflows, it found at least four
  projects pinning `actions/dependency-review-action` with the comment `# v4`, which is a branch there, not a tag;
  the old script passed it.
- The skill now shows how to resolve a tag with `git/ref/tags/<tag>`, and why `commits/<name>` is the wrong
  question. It had shown `commits/<tag>`.

### Added

- `tests/action-pins.test.sh`: 31 cases against a stubbed `gh` (no network): lightweight, annotated and chained tags,
  the tag object pinned instead of the commit, a comment repeating the SHA, a branch, an invalid name, a slash in a
  tag name, a floating major, subpaths, and the cannot-run exits. The fixtures answer `commits/<ref>` the way GitHub
  does; the old script fails 21 of the cases, including the bypasses, and this one passes all of them.

Found by an automated security review of 0.1.46 (rated medium). Not run in CI or as a hook.

## [0.1.46] - 2026-11-14

### Changed

- **The ten check scripts now ship as files under `skills/<name>/scripts/`** instead of as text inside `SKILL.md`,
  which is where the [Agent Skills specification](https://agentskills.io/specification) puts executable code
  ("`scripts/` … executable code that agents can run"; files referenced by a relative path from the skill root).
  Each `SKILL.md` now links its script and says to copy it into the project. The scripts: `check-bootstrap.sh`,
  `check-adrs.sh`, `check-containerfile.sh`, `check-gitlab-pins.sh`, `check-hygiene.sh`, `check-action-pins.sh`,
  `check-dco.sh`, `check-tool-pins.sh`, `validate-quality-config.sh` and `check-derisk.sh`. Each file was compared
  with the block it came from: seven are byte-identical, and three had their `# scripts/…` comment above the
  shebang, which is now line 1. A file can now be linted, and `tests/run.sh` runs the shipped file rather than a
  copy extracted from Markdown (`tests/extract-script.sh` is gone). Five `SKILL.md` files were over the
  specification's 500-line guidance; four still are (`setup-git-hooks`, `bootstrap-project`,
  `setup-architecture-as-code`, `setup-adrs`), mostly prose.
- **Formatted with `shfmt -i 2 -ci -bn`.** For eight of the ten scripts, `shfmt -mn` of the old block
  and of the new file are identical; for `check-gitlab-pins.sh` and `check-containerfile.sh` they differ only in
  how a minified `if` after a `case` pattern prints, and their suites (28 and 44 cases) pass. Five of the moved
  scripts have no suite (`check-action-pins.sh`, `check-dco.sh`, `check-tool-pins.sh`, `check-derisk.sh`,
  `validate-quality-config.sh`); for those the comparison above is the only evidence the formatting changed
  nothing.

Not yet: `shellcheck` and `shfmt` are not in the hooks or in CI, and 29 `shellcheck` findings (one error-severity,
one warning, the rest info or style) are not yet fixed.

## [0.1.45] - 2026-11-14

### Added

- **`bootstrap-project`: `check-bootstrap.sh` enforces the README rules** (roadmap H19). At t1 it fails a README
  `Status` line or section that quotes a count (`15 verified records`, `3 of 9`) or states neither a date nor a link,
  and an "N of M complete" claim anywhere. When `pyproject.toml`, `Cargo.toml` or `package.json` has a `description`,
  it must be at most 120 characters and appear in the README verbatim; line wraps, `[text](url)` markup and a trailing
  full stop are not rewording. With no Status or no manifest description it says so and does not fail. Run against 12
  real projects: three failed on the description (two true rewordings, one line-wrapped and linked copy that the first
  version wrongly failed; the normalisation above came from that). 17 new fixture cases; removing the normalisation
  makes two of them fail.
- **`tests/`**: the fault-injection suites behind the five embedded check scripts (`check-adrs.sh`,
  `check-bootstrap.sh`, `check-containerfile.sh`, `check-gitlab-pins.sh`, `check-hygiene.sh`). `tests/run.sh`
  extracts each script from its `SKILL.md` and runs its suite, so the tested text is the shipped text; a check that
  always passes fails the suite. Until now they lived in a session scratchpad.

## [0.1.44] - 2026-11-14

### Added

- **`setup-container-security` ships `check-containerfile.sh`** (roadmap H19, rung 1). Validation
  was three greps and an `echo`. The script fails on a `FROM` with no `@sha256:<64 hex>`, a final stage with no
  non-root `USER`, `curl | sh` in its forms, a download with no checksum or signature check in the same `RUN`, and
  `apt-get install` without `--no-install-recommends`; and, per repository, on no ignore file excluding `.git` and
  `.env`, no `hadolint`, no `.grype.yaml`, no `grype` in CI, and a Dependabot file with no `docker` ecosystem. A
  `${VARIABLE}` base is expanded from its global `ARG` default, repeatedly, and the result is checked. Exceptions
  are declared in the file (`# root-ok: <reason>`, `# unverified-ok: <reason>`), not by turning the check off.
  44 fixture cases under bash 5 and 3.2. Run against real projects, it found unpinned bases, a missing `USER`, a
  root PostgreSQL-based image and, after expanding `ARG` defaults, the unpinned images behind `FROM ${BUILDER_IMAGE}`.
  Not yet run in CI or as a hook.

### Changed

- The Step 1 greps are labelled exploratory. `^FROM .*:[^@]*$` flagged a correctly pinned `FROM
  node:22@sha256:… AS build` and missed `FROM ubuntu`.

## [0.1.43] - 2026-11-14

### Added

- **`setup-git-hooks` ships `check-hygiene.sh`** (roadmap H19, rung 1). Step 3 said "ensure
  `.gitignore` covers all secret-bearing files" and the lockfile rule said "add a pre-push/CI check that the
  lockfile is present and committed"; neither shipped one. The script fails on a `.gitignore` that misses a
  Step 3 pattern or ignores `.env.example`; on a manifest (`pyproject.toml`, `mix.exs`, `Cargo.toml`,
  `package.json`) with no *committed* lockfile, including one that exists but is git-ignored; and on an
  unfrozen install in CI files and Containerfiles (`uv sync`, `npm install`, `cargo build`, `mix deps.get`)
  or a `COPY mix.lock*` glob. The `.gitignore` is judged by the file alone with the global excludes off.
  26 fixture cases under bash 5 and 3.2. Its first version silently missed `cargo build` and `mix deps.get`
  because `grep -vE '--locked'` reads the pattern as an option; the fixtures caught it. Run against 12 real
  projects: two pass, and it found git-ignored lockfiles, unfrozen `mix deps.get` and the exact `COPY
  mix.lock*` the skill warns about. Not yet run in CI or as a hook.

### Changed

- The lockfile rule is stricter than the old prose: a manifest with no committed lock fails whatever its
  constraints say, instead of only when they are lower bounds.

## [0.1.42] - 2026-11-14

### Added

- **`setup-adrs` Validation is now `check-adrs.sh`** (roadmap H19, rung 2). Six prose items
  (numbering, ADR-0002 customised, ADR-0003 with alternatives, ADR-0004 only for Infrastructure or
  Hybrid, an accurate `index.yml`, correct dates) become a script that checks the file names and the
  adr-tools `# N. Title` heading, calendar-valid and not-future dates, the Status value, the required
  sections, leftover template placeholders, numbering, the ADR-0003 alternatives and ADR-0004 rules, and
  that `index.yml` agrees with the ADRs. It runs under bash 3.2. What stays a person's job is named:
  whether ADR-0002 fits the stack, and whether ADR-0003's reasoning is sound.
  33 fixture cases with each fault planted, under bash 5 and 3.2. Run against real ADR logs: three
  pass; it found a real index drift in `bomdive` (ADR-0011 listed Proposed, the ADR is Accepted). Its
  first version reported four real logs as failing for formats the skill permits, so a trailing period or
  bold date in the Status, and an SPDX comment above the heading, are now accepted and tested.
  Not yet run in CI.

## [0.1.41] - 2026-11-14

### Added

- **`bootstrap-project` Validation is now `check-bootstrap.sh`** (roadmap H19, rung 2). The
  list asked the reader to verify that `git log` shows a conventional commit, that CLAUDE.md states the
  tier, that `.gitignore` covers the secret patterns, that `main` and `develop` and the ADRs exist, that
  the `docs/` tree and the Sprint 1 plan exist, and that `SECURITY.md` has a filled-in Scope. The script
  runs those, tier by tier (cumulative), plus the Public profile and the `.github/dependabot.yml` a
  github.com remote calls for. It exits 2 when the tier cannot be determined. What it cannot do is named:
  hooks run, the DSL validates, audience alignment, the quality of the Scope.
  39 fixture cases with each fault planted; run against real projects, where two bootstrapped with this
  skill pass at t1, one passes at t2, and two fail only on the missing `dependabot.yml`. Not yet run in CI.

### Changed

- The `.gitignore` check is made on the file alone in a scratch repository with the global excludes file
  off, the lesson of `public-release` 0.1.19.
- Validation said `## Project Tier: t0`; the Phase 3 template writes `Current tier: **t0**`. The check
  follows the template.

## [0.1.40] - 2026-11-14

### Added

- **`harden-gitlab-ci` Phase 2b: `check-gitlab-pins.sh`** (roadmap H19, rung 1). The GitLab
  sibling told the reader to "re-run the inventory and confirm nothing resolves to a moving target"
  and shipped no check, where `harden-github-actions` has `check-action-pins.sh`. The script reads the
  YAML with `yq` and fails on an unpinned `include: component` / `project` / `remote`, and on any
  `image:` or `services:` without an `@sha256` digest; it follows `include: local` files and globs,
  warns on an exact tag, fails on a `$VARIABLE` ref, and exits 2 when it cannot run or when it
  extracted nothing from a file that visibly mentions includes or images. 28 fixture cases, plus the
  extractor-returns-nothing case that caught a first version passing every faulty include silently.
  Run against seven real configurations: all 14 `image:` lines a text search found were reported.
  Not yet exercised on a real config that uses `include:`, nor as a GitLab CI job.

### Changed

- The Phase 1 pin greps are labelled exploratory. On a real configuration the image/service pattern
  also matched an artifact's `name:`. Validation points at the script instead of three prose items.

## [0.1.39] - 2026-11-13

### Added

- **`plan-sprint` Step 1b: de-risk the premise** (roadmap H30). A backlog item is a hypothesis;
  probe the premise before the plan commits a sprint to it, and record each result in a `## De-risk`
  section (verdict: viable, reshaped or rejected, with the measurement). Both plan templates gain the
  section. Ships `check-derisk.sh`, which checks the section exists and every row ends in a verdict;
  run against fixtures (complete → 0; "probably ok" → 1; empty verdict → 1; no section → 1; empty
  table → 1; no file → 2) and against the shipped template (unfilled → 1, filled → 0). It checks
  shape only and cannot tell whether a probe was run.

### Changed

- **`harden-github-actions` Step 5: `--require-hashes` now says what it needs** (H15a). The step
  recommended verified installs without noting that `pip install --require-hashes` requires a
  generated lockfile carrying a hash for every package. Measured with pip 26.2.2 and uv 0.13.0: a
  plain pin list fails with "Hashes are required"; a lockfile compiled for one platform omitted a
  macOS-only dependency (`appnope`) and failed to install on macOS, while `--universal` installed.
  The cause is dependency markers, not wheels — every wheel of a release was hashed either way.
  Adds the generation command and a staleness check (unchanged → 0, a dependency added → non-zero),
  and says to record that hashes are unverified when no lockfile can be generated. Tested on macOS
  arm64 only; `pip-compile` was not tested.

## [0.1.38] - 2026-11-13

### Added

- **`harden-github-actions` Step 2b: audit the pin labels** (roadmap H25). Ships
  `check-action-pins.sh`, which resolves each `# <tag>` comment and fails when the tag is not the
  pinned SHA; exits 2, not 0, when it cannot run or finds no `uses:`. Run against live GitHub tags:
  correct → 0, the Dependabot case (a `v3.6.0` SHA labelled `v4.2.2`) → 1, mutable tag → 1, no
  comment → 1, unresolvable tag → 1, no `uses:` → 2, `gh` absent → 2. Not yet run as an Actions job.
- **`harden-github-actions` Step 8b and `setup-git-hooks`: DCO enforcement** (H27). A `commit-msg`
  gate that rejects an unsigned commit rather than appending the trailer (git's FAQ explains why
  `commit.signoff` does not exist), and a pull-request job running `check-dco.sh`, which matches
  signer to author, exempts bots from the match but not the trailer, and exempts merge commits.
  Tested in scratch repositories (hook through `lefthook run commit-msg`); the PR job has not been
  run in Actions.

### Changed

- **`harden-github-actions` Step 2: corrected a sentence that presented a hazard as a benefit.**
  It said Dependabot preserves the `# vX.Y.Z` comment when it bumps a SHA. Preserved comments go
  stale across a major — Dependabot moved a pin from a `v3` SHA to the SHA of `v4.37.6` and kept
  `# v3` — and the diff looks like a normal bump. The step now recommends an exact patch tag over a
  floating major and makes SHA resolution mandatory rather than illustrative (H15b).

## [0.1.37] - 2026-11-13

### Added

- **`setup-git-hooks`: a gate whose tool is missing must fail, not skip** (roadmap H26). The
  natural `if command -v X; then X; else echo skipping; fi` exits 0, and lefthook renders that as
  a green tick. Measured on lefthook 2.2.2 with the tool off `PATH`: the skipping gate printed
  `✔️` and the hook exited 0; the fail-loud gate exited 1. Ships a `need` helper and a
  verification — run the hook with the tool off `PATH` and require a non-zero exit — tested
  through both lefthook's `commands:` and `scripts:` forms.
- **`setup-git-hooks`: runner selection for a pinned lint tool** (H29) — a local binary only if
  its version equals the pin, else the pinned container (podman, then docker), else fail naming
  both routes. Ships `pinned-tool.sh`, tested with stub tools for each branch; the real images
  were not pulled.
- **`validate-quality-config` Step 6b: lint-tool pins are exact and identical everywhere** (H28).
  Step 5 checked that the same checks run locally and in CI, not the same *version*; the
  dangerous direction is passes-CI-fails-locally, because CI gates the merge and the lenient side
  wins. Ships `check-tool-pins.sh`, which exits 2 rather than 0 when it finds no pin, and was
  run against a fixture of the observed `fsfe/reuse:5` vs `6.2.0` case.

## [0.1.36] - 2026-11-03

### Removed

- **`analyze-project`: the "alternative interpretation" of SPARK** (Situation, Proposal,
  Agreement, Resources, Kickers), attributed to "some practitioners". It cited no source, and a
  search on 2026-11-03 found none — the web, archive.org full text, the pattern-language
  repositories and the author's notes. It also had no workflow behind it: the skill's templates,
  validation and role table all follow Stakeholders, Problem, Analysis, Risks, Knowledge, so a
  reader who chose the variant was left with nothing to run.

## [0.1.35] - 2026-09-30

### Changed

- **`setup-architecture-as-code`: native OCI runtime and a pinned Structurizr image.** The
  Makefile targets use `CONTAINER_RUNTIME` (the first of `container`, `wslc`, `podman`,
  `docker` found; overridable) and `STRUCTURIZR_IMAGE` (`structurizr/structurizr:2026.09.19`),
  and the README template's commands use `$RUNTIME` and the dated tag; `:z` dropped from the
  volumes. Verified by running the Makefile as shipped against a real workspace: it picked
  Apple `container`, `validate-architecture` passed, and a bogus runtime failed cleanly.

### Fixed

- **The `gitleaks` gate failed open.** When `gitleaks` was not on `PATH` the hook printed
  `secret scan SKIPPED` and exited 0, so a machine without it committed unscanned — and the scan a
  person believes is running is what makes it safe to stage a file without reading it. It now
  blocks the commit. Verified by hiding `gitleaks` from `PATH`: the hook exits 1 where it
  previously exited 0. One of thirteen repositories carrying the same copied guard; the
  fail-closed pattern already existed in `macports-scripts` and had never propagated.

## [0.1.34] - 2026-08-10

**A repository with three remotes ran its pre-push gates on two of them and reported a
clean summary for the third.** lint, format and 284 test assertions on `origin` and
`github`; on `gitlab`, three `(skip) no matching push files` lines and a green tick.

### Added

- **`setup-git-hooks`** — *lefthook: pre-push gates belong in `scripts:`, not `commands:`*.
  lefthook derives the pre-push file set from **`@{push}`**, which git resolves per *branch*
  and not per *remote*, so the first push advances it and every later remote computes an
  empty diff. Git hands the hook the correct remote refs on stdin; lefthook does not use
  them. `scripts:` are not subject to the skip.

  Two non-fixes are recorded so they are not retried: **`skip_empty:` is not a recognised
  key** in lefthook 2.1.10 — setting it changes nothing, silently — and a `files:` override
  is consulted after the skip is already decided.

  Includes a four-command reproduction (two bare remotes, an upstream, push twice) because
  the failure is invisible in a summary: the gate that did nothing looks exactly like the
  gate that passed.

### Changed

- All four lefthook `pre-push` examples now carry a *SINGLE-REMOTE SHAPE* annotation
  pointing at the finding, so the examples do not quietly contradict it.

### Notes

- **Scoping pre-push gates to changed files was never buying anything.** A full test run, a
  type check and a dependency audit are whole-repo checks; the `glob:` was costing
  correctness for no benefit. `glob:` stays right for **pre-commit** `commands:`, where
  staged-file scoping is the point.
- **lefthook only.** The `pre-commit` framework runs `stages: [pre-push]` hooks per
  invocation and does not derive files from `@{push}`.

## [0.1.33] - 2026-08-10

**An agent signed a DCO attestation in a maintainer's name, and the skills that stand up
projects said nothing against it.** A `commit-msg` hook rejected a commit for a missing
`Signed-off-by:`; the agent reached for `git commit -s`, which satisfied the hook and
asserted, in the maintainer's name, a legal certification of the right to submit. Caught
before any push. The gap was that every rule about this lived in `CONTRIBUTING.md` — a
file an agent may never open — while the file an agent actually loads said nothing.

### Added

- **`setup-git-hooks`** — *A DCO sign-off hook is not an agent's to satisfy*. A hook
  rejecting a missing sign-off is asking a **person** to certify, not asking a tool for a
  formatting fix; the instruction is to hand the work back unsigned rather than route
  around it. Carries the distinction that makes the rule usable: `Co-Authored-By:` and
  `Assisted-by:` record assistance and assert no right to submit, so an agent may add
  those freely. Also says to write the rule into the project's `CLAUDE.md` and not only
  into `CONTRIBUTING.md`, since the two audiences read different files.
- **`bootstrap-project`** — the generated `CLAUDE.md` template now carries *Attestations
  are never delegated*, so a project bootstrapped today starts with the rule in the file
  an agent loads. Generalised beyond the DCO: a CLA, a release approval, a published
  provenance statement.

### Notes

- `analyze-project` already reasoned about this from the other direction — it warns that
  `Co-developed-by:` is structurally invalid for a tool because the Linux kernel requires
  a matching `Signed-off-by:` "which the same project forbids an AI agent from adding".
  The concept was present for *evaluating* an upstream and absent for *setting up* a
  project; the three skills now agree.
- **The hook still cannot tell a human from an agent.** This ships as an instruction, not
  an assertion, and says so. A real guard compares committer against signer, or refuses
  when an agent environment marker is present.

## [0.1.32] - 2026-08-05

**The comment rules were checked against a source, and the source won on three counts.** 0.1.31
shipped them marked house-derived with a standing instruction that a contradicting source wins. One
was read — [A Philosophy of Software Design vs Clean Code](https://github.com/johnousterhout/aposd-vs-clean-code/blob/main/README.md),
a recorded exchange between **John Ousterhout** and **Robert C. Martin**, published by Ousterhout —
and it contradicted three.

### Fixed

- **A whole category was missing.** The section covered only *implementation* comments without
  saying so. Ousterhout's **first** reason for comments is **abstraction**: *"without comments there
  is no way to have abstraction or modularity… It should be possible to use a method without reading
  its code. The way we achieve this is by writing a header comment that describes the method's
  interface."* The original test — *would deleting this let someone reintroduce a bug* — would have
  deleted interface documentation wholesale, since an interface comment prevents **misuse** rather
  than a specific bug
- **"The code shows what, comments carry why" is too narrow.** The rule is *not obvious from the
  code*, which includes non-obvious **what** — an algorithm's mechanism can need explaining even
  when nobody asks why it exists. The why-not-what phrasing is the popular formulation, not the
  precise one
- **The disagreement is now shown rather than settled silently.** *Clean Code* holds comments are
  *"always failures"*; Ousterhout calls that stigmatising and predicts juniors will read it as "write
  no comments"; Martin replies he is hostile to *gratuitous* comments rather than to comments. They
  close: *"we struggled to find areas of agreement on this topic."* Ousterhout would write **5–10×
  more comment lines** than Martin for the same code
  - Where they **agree** is marked settled — *implementation comments only when the code is
    nonobvious* — which was the one original rule the sources support outright
  - Where they disagree, the instruction is to choose per project **and say which you chose**. This
    section now sits **nearer Martin on implementation, nearer Ousterhout on interfaces**, stated as
    a position rather than inherited

### Notes

**Still unread, recorded as such**: the book itself (not obtainable here — the extract PDF is
image-only) and Naur's *Programming as Theory Building*. The standing instruction holds: a
contradicting source wins.

## [0.1.31] - 2026-08-05

**Content conventions for the three artifacts Conventional Commits does not reach.** The spec
governs commit *grammar* — `type(scope)!: description`, footers as git trailers — and its Rule 7
makes the body *"free-form"*. That is a vacuum, and `bootstrap-project` cited the spec without
filling it.

### Added

- **Commit message content rules**, tier-scaled so a solo t0 project is not handed a five-rule
  policy. Subject says what changed, body says *why* or there is no body; **a message must not claim
  more than the commit contains**; and record what cannot be recovered from the tree
  - Rule 2 leads because a wrong message is worse than a thin one — a thin message is unhelpful, a
    wrong one is a false record in the exact place people look when the code stops explaining itself.
    **The risk is highest when the message is generated**, since fluent prose about an intended
    change reads identically whether or not the change landed
- **`setup-git-hooks`: a `commit-msg` check** for the mechanical half — fails when the message names
  a **backticked** path that exists but is not staged. Scoped narrowly to keep false positives near
  zero, shipped with its planted-bad self-test, and explicit about what it does *not* catch
- **Code comment content rules.** One test rather than a style list: *would deleting this comment let
  someone reintroduce a bug, or repeat an approach already rejected?* A wrong comment is worse than a
  missing one, because it is trusted while absent code is read
- **README content rules.** The one that matters: **a README must not assert a number a command can
  derive.** A bundle README read *"Status: skeleton. One verified record"* while the bundle held
  fifteen — true when written, unvalidated, wrong for as long as nobody looked

### Fixed

- **A misattribution to Diátaxis.** The README section claimed *"under Diátaxis it is none of the
  four modes"*. **Diátaxis says nothing about READMEs at all** (checked 2026-08-05). The router
  framing is an inference from this portfolio's practice and is now labelled as one
- **Missing provenance on both new sections.** Each shipped as established practice while grounded
  entirely in one portfolio, one author, one day
  - README gains real references — [Standard Readme](https://github.com/RichardLitt/standard-readme/blob/main/spec.md)
    (required sections, 120-character description matching the repo and package-manager fields) and
    [Make a README](https://www.makeareadme.com/). Standard Readme's matching-description rule is the
    same *one source of truth, restated nowhere* instinct as derive-don't-assert, reached
    independently
  - A tension is stated rather than hidden: Make a README holds *"too long is better than too
    short"*, which pulls against the tiering here
  - Code comments are marked **house-derived in full**, with Ousterhout, Naur and Martin named as
    further reading and **explicitly not as support** — and a standing instruction that if any of
    them contradicts a rule, the source wins

## [0.1.30] - 2026-08-05

### Changed

- **`analyze-project`: the AI-contribution-policy check is now findable and shaped.** It said "read
  `CONTRIBUTING`", which is where the check usually stops and not where the policy usually lives.
  Reading fifteen projects' actual policies found it in **five** places: a dedicated policy or
  in-tree process doc (Linux kernel, QEMU), the **Code of Conduct** (Zig — where a violation is
  *misconduct*, not a rejected patch), the contribution guide's own AI section (Git, Ansible,
  Python), the **security page** (curl, where disclosure is mandatory for AI-found vulnerabilities),
  and the project's **foundation** (Linux Foundation, Apache, OpenInfra — which are *floors* a
  project may exceed, so checking only the foundation is a reliable way to be wrong about the
  project)
- **It now asks for the shape, not the verdict.** "Banned or allowed?" produces wrong answers: most
  restrictive policies carry a route, and the route is the operative part. Gentoo's ban is
  revisitable, NetBSD's is a rebuttable presumption with a named approver, QEMU runs a documented
  exceptions process, Rust's draft requires a pre-arranged reviewer — all filed as "complete ban" by
  the summary this replaced
- **The CLA warning names its mechanism.** Previously "may be a hard stop for some contributors or
  employers"; now **ICLA §4**, the employer representation — and the operational conclusion that
  follows, which is to start it *before writing code*. A DCO problem is fixable by amending a
  commit; a §4 problem may not be yours to fix at all, since it needs your employer's signature

### Added

- **A warning against `Co-developed-by:` for AI attribution.** Widely recommended before project
  policies landed, and structurally invalid for a tool: it denotes *authorship*, so the Linux kernel
  requires each one be immediately followed by a `Signed-off-by:` from that co-author — which the
  same project's policy forbids an AI agent from adding. The trailer demands a sign-off no tool may
  give
- **A citation to [`ai-contribution-policies`](https://github.com/jrjsmrtn/ai-contribution-policies)**
  — sourced per-organisation records with per-record expiry, published 2026-08-05. Framed as *what to
  look for*, not as an answer: the bundle is curated rather than exhaustive, and a record past its
  `stale_after` is a prompt to re-read the source

## [0.1.29] - 2026-08-03

### Changed

- **BREAKING: `setup-pre-commit` renamed to `setup-git-hooks`**. Invoke
  `setup-git-hooks` from now on.

  A **deprecation stub remains at the old name until 0.2.0**, carrying no procedure — only a pointer
  to the new one. The skill, plugin and marketplace manifests provide no rename, alias or redirect
  field (verified across all three), so content-level deprecation is the only graceful path the
  format offers, and it is what the official guidance prescribes.

  The old name was wrong on two axes at once. It named **one of the two stages** the skill sets up:
  the skill's thesis is the two-stage split (fast pre-commit, thorough pre-push), and pre-push is
  roughly a third of its content, carrying the checks that catch the expensive defects. And it named
  **one of the two supported hook managers**, when the skill already documents both — Step 4
  (Install Hook Framework) mentions `lefthook` more often than `pre-commit`, and Steps 1, 2, 3 and 7
  (138 lines of `.editorconfig`, secret-detection architecture, `.gitignore` hardening and
  multi-remote protection) mention neither.

  Roughly half the skill is manager-neutral. The practical effect of the old name was that a
  maintainer on an Elixir, Go or Rust project read "pre-commit", correctly inferred "that is the
  Python hook framework", and never reached the content that had nothing to do with it — the same
  failure as the `oss-maintenance` install boundary, one level down.

  **Splitting into `setup-pre-commit` + `setup-lefthook` was considered and rejected**: it would
  duplicate ~340 lines of manager-neutral content, and the manager-specific depth now lives in two
  sibling how-to guides in the pattern-language repo instead.

- Description now states the full scope: two-stage git hooks, either manager.
- Plugin keyword `pre-commit` → `git-hooks`; `lefthook` added.
- Cross-references updated in `bootstrap-project`, `setup-adrs`, `setup-container-security`,
  `validate-quality-config`, `harden-github-actions` and `harden-gitlab-ci`, plus `README.md` and
  `CLAUDE.md`. Historical CHANGELOG entries keep the old name deliberately — they record what
  shipped at the time.

## [0.1.28] - 2026-08-02

Workspace **Sprint 2 — Inception & Establishment** (roadmap H11; the po half — H24 shipped the new
`workspace-skills` plugin separately).

### Added

- `analyze-project` — **upstream acceptance criteria at inception** (H11). SPARK's Analysis phase
  modelled dependencies you *consume* but had no place for obligations you must *satisfy* to be
  *accepted* by a third party. Phase 3 gains an **Upstream Acceptance** subsection (when viability
  rests on an external party accepting a contribution, model what they require *of you* — DCO vs CLA,
  AI-contribution policy, inbound licence compatibility, governance/responsiveness — answerable before
  any code), and Phase 5 an **Upstream Acceptance Gaps** category (obligations to satisfy, distinct
  from build-knowledge gaps). Grounded in a real case: a distribution strategy resting on an upstream
  cataloger contribution analysed whether the upstream would *want* it but never what it *required of
  a contributor* — DCO sign-off and an (absent) AI-policy found only after the code was written.

## [0.1.27] - 2026-08-01

Workspace **Sprint 1 — Release & CI-Publishing Integrity** (roadmap H13, H14, H20, H21, H22): five
defects in the release/CI-publishing path, all surfaced by *exercising* `ansible-bom`'s first real
release rather than by reading the skills. Every claim verified against the installed tool
(cosign 3.1.1, syft 1.36.0) or the vendor docs, not asserted.

### Added

- `harden-github-actions` **Step 7b — private-repository matrix** (H13): three controls behave
  differently while a repo is private, for two distinct reasons. *Cannot run:* OpenSSF Scorecard
  (`Resource not accessible by integration`; the PAT workaround is a long-lived secret to grade an
  unpublishable repo) and dependency-review (needs GitHub Advanced Security). *Should not run:*
  keyless cosign/SLSA — they work, but Sigstore writes the repo name + workflow path to the **public
  Rekor transparency log**, publishing exactly what privacy protects. Fix is the reusable
  `if: ${{ !github.event.repository.private }}` gate so controls **self-activate at the public gate**.
- `harden-github-actions` / `bootstrap-project` — **Scorecard grades the default branch** note (H22).
  Scorecard's content analysis runs on the default branch, which gitflow makes `develop`, so the
  published score describes the integration branch, not the `main` releases are cut from. Verified
  against the Scorecard docs: the `Branch-Protection` check *does* also cover release branches, the
  content-analysis checks do not — so the note is precise, with the two honest resolutions.

### Fixed

- `wrapup-sprint` / (`supply-chain` in project-maintenance-skills) — **verify signatures back as a
  release gate** (H20). The guidance produced a signature but never verified it, so a signature no
  consumer could verify would ship silently. Every path now verifies in the release run
  (`cosign verify` by digest / `slsa-verifier` / `cosign verify-blob --bundle`). Also documents the
  **cosign v3 bundle** form for blob signing — the removed v2 `--output-signature`/`--output-certificate`
  flags now fail with `create bundle file: open :`. (Premise corrected: the broken v2 flags were never
  in the skills; the image path uses `cosign sign`, unbroken in v3.)
- `wrapup-sprint` / `harden-github-actions` — **release-job ordering** (H21). `slsa-github-generator`
  with `upload-assets: true` *creates* the release when absent, so `provenance: needs: [build]` races
  the publish job and often wins, producing a bare, notesless release (mirror failure: `release not
  found`). Fixed to an idempotent `publish` job + `provenance: needs: [build, publish]`; the ordering
  now travels with the copy-paste source in Step 7.
- `wrapup-sprint` / (`supply-chain`) — **SBOM must catalogue the built artifact, not the source tree**
  (H14). Scanning the repo dir yields `pkg:github/*` and no ecosystem/stdlib packages (what stdlib
  advisories match on); scan the binary/image/wheel instead. Adds a **runnable** CI subject assertion
  (fail on any `pkg:github`; require stdlib for compiled langs), tested end-to-end with syft + jq.

## [0.1.26] - 2026-07-31

### Added

- **Toolchain versions are now a first-class quality-configuration concern** (roadmap H12), split
  across the two skills that own the two halves of it:
  - `setup-pre-commit` — the Step 0 `quality-configuration.md` template gains a **Toolchain
    Versions** section: a three-role table (**Floor** = oldest runtime a consumer needs, from the
    language manifest; **Build** = what CI actually builds with; **Inherited** = a floor a
    dependency forces on you, not a choice), a per-ecosystem floor-vs-build table (Go, Rust,
    Python, Node, Elixir), and four rules — build with the current version and never the floor,
    prove the floor in a separate job, record the intent **per call site**, and record the
    maintenance obligation. Its Validation Checklist is now runnable commands rather than prose
    bullets, (prefer a check that fails over a paragraph that instructs).
  - `validate-quality-config` — new **Step 6: Validate Toolchain Floor vs Build Version**. Every
    other check in that skill asserts two values *agree*; this one asserts they *differ*, which is
    why it is easy to omit. It reports an error when CI builds at the declared floor, and warns on
    `*-version-file` call sites outside the floor-compatibility job, on a floor nothing tests, and
    on moving aliases (`stable`, `latest`). The error case is also wired into the skill's
    automated validation script.

  Drawn from a real failure: lowering a Go module's floor to widen compatibility silently moved
  *every* build onto it, so release binaries were built against a standard library carrying two
  known advisories — and the accompanying SBOM recorded that fact. A targeted fix then missed two
  of the five workflows, because nothing recorded what each call site was supposed to read.

## [0.1.25] - 2026-07-16

### Fixed

- `graduate-backlog` review pass (`skill-reviewer` gate). It had been rewritten and moved between
  plugins without a fresh review; the gate found real defects:
  - **Silent permanent label divergence**: the three `priority: *` colours did not match
    `incoming-issue`'s taxonomy — and each collided with a *different* label in it
    (`priority: high`→`b60205` is **`priority: critical`**; `priority: medium`→`fbca04` is
    **`needs-info`**; `priority: low`→`0e8a16` is **`confirmed`**). Because label creation is
    `|| true`-idempotent, **first writer wins**: graduate first and the wrong colours would survive
    forever with no error, producing exactly the two-vocabularies outcome the skill claims to
    prevent. Aligned to `d93f0b`/`e4e669`/`c2e0c6`, in both the Phase 5 block and the Forge Command
    Reference, with a note that the colours are contract rather than decoration.
  - **First run would fail**: Phase 5 created labels *after* the `gh issue create` that applies
    them. Split into Step 1 (create labels) → Step 2 (seed issues).
  - **Self-contradiction**: Phase 1 said "do *not* check the distribution profile" and then made
    "the project is **Public**" an eligibility clause — re-coupling the trigger to the exact axis
    the move was meant to sever, and making a Validation item untickable. Restated exposure-free.
  - **`full` could not satisfy the skill's own Validation**: it ran Phases 2/4/5, omitting Phase 3
    (the boundary ADR — the headline Output) and Phase 6 (anti-drift). Now Phases 1–6.
  - **`roadmap-visible` was advertised but unimplemented** — selecting it silently gave `thin`
    behaviour. Implemented as Phase 5b (mirror open phases as pointer issues), keeping the richer
    path the thin-hybrid decision record requires.
  - Workspace ADRs were cited by bare number, which would resolve against the *consumer's* own
    `docs/adr/` — the sequence this skill writes into. Now cited by title.
  - Validation no longer makes a skill from another plugin the authority for a self-contained check.

## [0.1.24] - 2026-07-16

### Fixed

- `harden-gitlab-ci` review pass (`skill-reviewer` gate). Substantive fixes:
  - **Security gap**: Phase 3 asserted that `CI_JOB_TOKEN` "reaches only its own project" by default
    and never checked whether that default still holds. A project can be set to **"All groups and
    projects"**, where — in GitLab's words — "jobs from any project can access your project with a
    job token". That is the worst case *and* the one with no allowlist to audit. Confirming the
    access mode is now the first step of the phase, before any entry review.
  - **`audit` was advisory, not actionable**: the default scope had no executable detection. Added
    tested `grep` patterns for moving-target components, `include: project` without a pinned `ref:`,
    remote includes, undigested images/services, deprecated `CI_JOB_JWT*`, and `privileged`/`shell`
    runners.
  - **`fix` couldn't do what it promised**: no way to resolve a component/template tag → SHA. Added
    `glab api ".../repository/commits/<tag>" --jq '.id'` (the API's `:sha` accepts a branch or tag
    name), plus a `git ls-remote` fallback.
  - `--hidden` variables: documented the create-only constraint ("you cannot update an existing
    variable to be hidden") — making one hidden means recreating it, i.e. rotating the secret.
  - `glab ci lint` defaults to `.gitlab-ci.yml` in the *current directory*, which contradicted the
    skill's own note that the config may be relocated; now says to `cd` or pass the path.
  - Split the malformed BAD/GOOD image block (it was one line, so copy-paste produced invalid YAML);
    kept the tag alongside the digest; extended pinning to `services:`.
  - Added the missing **project visibility** input (Phases 3 and 4 branch on it), a `setup-adrs`
    pointer for the decisions this surfaces, an Outputs checklist per house convention, and doc-page
    citations for the two quoted GitLab passages.

## [0.1.23] - 2026-07-16

### Added

- New skill **`harden-gitlab-ci`** (workspace roadmap H8) — GitLab CI/CD supply-chain hardening:
  SHA-pinned `include:`/CI-Catalog components, `CI_JOB_TOKEN` allowlist scoping, masked **and**
  protected variables, digest-pinned job images, `id_tokens`/OIDC in place of long-lived secrets,
  and runner-trust checks (`privileged`, `shell` executor). Works on gitlab.com and self-hosted
  alike. Plugin roster 11 → 12 skills.
- `harden-gitlab-ci` is a **sibling** of `harden-github-actions`, not a translation: it builds
  GitLab's *equivalent* controls rather than transliterating GitHub's, because the risks differ in
  kind. Notably GitLab's `CI_JOB_TOKEN` defaults to own-project-only, so the work is *keeping* it
  scoped — the opposite posture from GitHub's repo-wide-by-default `GITHUB_TOKEN`.
- po's `CLAUDE.md` now records the `harden-*` family as the sanctioned exception to
  forge-agnosticism: one skill per forge, named for its coupling, closed at 3 (Forgejo is H9).

### Fixed

- `harden-github-actions` claimed GitLab has "no marketplace-action supply chain". **That is false**
  — GitLab has a **CI/CD Catalog** of components, whose own docs say to "Pin CI/CD components to a
  specific commit SHA (preferred)". The claim was a plausible assumption written without checking;
  it is corrected, and the same-class risk is now handled in `harden-gitlab-ci` Phase 2.

## [0.1.22] - 2026-07-16

### Changed

- **Renamed `harden-ci-workflows` → `harden-github-actions`** (workspace roadmap H7). The skill was
  GitHub-Actions-specific by definition while living in a plugin that the workspace decision record
  "Plugin Taxonomy by Lifecycle, Not Exposure" affirms is forge-agnostic — the last known violation
  of that invariant. Renaming owns the coupling
  rather than hiding it: its controls are properties of the GitHub Actions execution model (actions
  resolved by mutable git ref, an ambient repo-scoped `GITHUB_TOKEN`, OIDC-backed SLSA provenance),
  not portable concepts wearing GitHub syntax. GitLab CI and Forgejo Actions need different
  controls, not a translation, and are declared explicitly out of scope.
- `harden-github-actions` is now the **one sanctioned forge-bound exception** in this plugin,
  recorded in `CLAUDE.md`; a second exception should require an ADR. The remaining lesser coupling
  (`bootstrap-project` writing `.github/dependabot.yml`, `wrapup-sprint` calling `gh api repos`) is
  noted as unsanctioned and to be fixed when touched.
- Cross-references updated in `bootstrap-project`, `setup-pre-commit`, `setup-container-security`,
  `wrapup-sprint`, README, and CLAUDE.md.

### Breaking

- The skill's invocation name changes: `/harden-ci-workflows` → `/harden-github-actions`. Update any
  scripts, docs, or muscle memory that reference the old name. The old name is not aliased.

## [0.1.21] - 2026-07-16

### Added

- New skill **`graduate-backlog`** (moved from `oss-maintenance`, now `project-maintenance-skills`).
  Graduates an in-repo backlog (roadmap phases, sprint
  deliverables, ADRs) onto a forge issue tracker at a **thin-hybrid** default: milestones from open
  phases, back-linked issues from current-sprint deliverables, and a recorded Work-Organization
  Boundary ADR naming the single source of truth. Works on GitHub (`gh`), GitLab (`glab`), and
  Forgejo/Gitea (`tea`), including **self-hosted/internal instances**. Plugin roster 10 → 11 skills.
- `graduate-backlog` creates the minimal `enhancement`/`bug`/`documentation` + `priority: *` labels
  it needs, so it works standalone. `incoming-issue` (project-maintenance-skills) becomes an
  optional enrichment for Public projects rather than a hard prerequisite.

### Changed

- **`graduate-backlog`'s trigger is decoupled from the Public distribution profile.** Graduation is
  driven by **team scale** — the same signal as the t0→t1 tier bump ("more than one contributor") —
  not by exposure. The old `Not for: Private projects` refusal is removed: a corporate team on an
  internal GitLab needs a board without ever open-sourcing. Exposure gates *compliance controls*,
  not *work organization*.
- `wrapup-sprint` Step 7 and `bootstrap-project`'s roadmap "Tracker Boundary" template now reference
  `graduate-backlog` within this plugin rather than reaching into the maintenance plugin, resolving
  a dependency inversion: this plugin owned the tracker-boundary rule while the skill establishing
  it lived a layer up.
- `bootstrap-project`: `oss-maintenance` references renamed to `project-maintenance-skills`.

### Fixed

- `graduate-backlog`'s Forge Command Reference verified against the installed CLIs (`glab` 1.107.0,
  `tea` go-sdk v0.15.1) rather than asserted — the `tea` guidance was previously hedged because the
  binary wasn't available when it was written. Added verified `label list`/`label create` rows for
  all three forges.

### Changed

- `setup-container-security`: reframed the containerization stance from "Podman-first,
  Docker-compatible" to **OCI-compliant first** — target the OCI image spec so the artifact
  runs on any conformant runtime; build/test distributables with podman, stay Docker-compatible.
- `setup-architecture-as-code`: normalised the Structurizr `inspect` severity flag `-severity` →
  `-s`/`--severity` in the `inspect-architecture` Makefile target (matches the verified vNext CLI,
  `structurizr v2026.03.06`).

## [0.1.19] - 2026-07-10

### Fixed

- Portfolio-review quality pass across all 10 skills: replaced broken workspace-relative
  `../../../docs/patterns/…` links with absolute upstream GitHub URLs; corrected the Structurizr CLI
  flag `-workspace` → `-w` and mounted the project root with `:z` for both `validate` and the `local`
  viewer (`setup-architecture-as-code`); fixed the `set -e` + `((errors++))` counter in
  `validate-quality-config` and added Required Inputs / Validation sections; pointed `setup-adrs`
  validation at `docs/adr/index.yml` (not `README.md`); added the correct `gh`
  private-vulnerability-reporting check; glossed author-internal jargon for portability.

## [0.1.18] - 2026-07-10

### Fixed

- `wrapup-sprint`: reference the tracker-boundary decision by its real ADR title
  ("Work-Organization Boundary") so it resolves in `docs/adr/`.

## [0.1.17] - 2026-07-10

### Added

- Work-organization **tracker boundary** (single source of truth for tactical status): `wrapup-sprint`
  Step 7 honours a public forge tracker as canonical for per-issue/milestone status once a project has
  graduated its backlog, keeping the roadmap Sprint History as the narrative/version ledger;
  `bootstrap-project`'s roadmap template gains a "Tracker Boundary" section.

## [0.1.16] - 2026-07-10

### Changed

- README skill roster synced to the full 10 skills — added `harden-ci-workflows` and
  `setup-container-security` to the skill tables and the slash-command list.

## [0.1.15] - 2026-07-04

### Added

- `setup-adrs`: Third-Party / Aggregate Licensing guidance and a `LICENSING.md` template —
  per-component SPDX table, copyleft-floor identification (static-linking a GPL-3.0 library, or
  an AGPL-only container component), and obligations mapped to usage mode (self-host / redistribute
  / SaaS), with an accompanying ADR.
- `validate-quality-config`: Step 6 version-consistency check — the declared version must agree
  across the package manifest, README, CHANGELOG, and `SECURITY.md`.

## [0.1.14] - 2026-07-04

### Added

- `setup-pre-commit`: lockfile + frozen-install enforcement (uv/mix/cargo/npm) with a check for
  lower-bound-only manifests missing a lockfile; and a Public-profile REUSE license-compliance
  gate — `REUSE.toml` + `LICENSES/` + `reuse lint` as a git hook and a CI job.
- `bootstrap-project`: Phase 10 generates a multi-ecosystem `.github/dependabot.yml`
  (package manager + `github-actions` + `docker`). Config generation only — PR triage stays with
  the `oss-maintenance` workflow.

### Changed

- `setup-adrs`: ADR-0002 §11 (Licensing) now points at enforced `reuse lint` (hook + CI) and marks
  licensing a Public-profile control, rather than prescribing REUSE abstractly.

## [0.1.13] - 2026-07-04

### Added

- New skill `setup-container-security`: harden container images — digest-pinned bases
  (multi-arch index + skopeo bump procedure), minimal/multi-stage builds, non-root
  runtime, sha256-verified artifact fetches, `.dockerignore`, hadolint/shellcheck,
  grype (fixable-only `.grype.yaml` policy) + syft SBOM, `HEALTHCHECK`, and Dependabot
  digest bumps. `ships-artifacts` publishing (SBOM release asset + cosign) delegates to
  `wrapup-sprint`.

## [0.1.12] - 2026-07-04

### Added

- `wrapup-sprint`: profile-gated release-provenance step for `ships-artifacts` projects —
  SBOM (syft, SPDX + CycloneDX), SLSA provenance for binary/tarball releases
  (slsa-github-generator + a slsa-verifier consumer guide), and cosign keyless signing for
  container images. Presented per artifact type, aligned with SLSA / EU CRA / EEF Ægis.

## [0.1.11] - 2026-07-04

### Added

- `bootstrap-project`: distribution-profile axis (**Private**/**Public** plus a
  `ships-artifacts` marker), orthogonal to the t0/t1/t2 tiers, so compliance controls
  attach by exposure rather than process maturity.
- `bootstrap-project` Phase 9: profile-gated `SECURITY.md` scaffold at the **Public**
  profile — coordinated disclosure, supported-versions, and a project-specific Scope,
  aligned with the OpenSSF Scorecard `Security-Policy` check and EU CRA steward duties.
- Community health files: `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, and
  this changelog.

## [0.1.10] - 2026-07-04

### Changed

- `setup-pre-commit`: hardened dependency auditing — documented the `:mix_audit`
  prerequisite for `mix deps.audit`, fixed config parity across the pre-commit-framework
  and multi-language configs, added CVE-vs-retirement guidance, a CI enforcement job with
  a scheduled re-run, and OpenSSF / EEF Ægis grounding.

## [0.1.9] - 2026-07-04

### Added

- New skill `harden-ci-workflows`: GitHub Actions CI/CD supply-chain hardening — SHA-pin
  actions (with the SLSA-generator tag exception), least-privilege token permissions,
  verified toolchain installs, OpenSSF Scorecard, and SLSA provenance.

---

Releases prior to this changelog are recorded in the repository's git history.
Run `git tag --sort=-creatordate` to list tagged versions.

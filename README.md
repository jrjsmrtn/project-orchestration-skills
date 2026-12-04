<!-- SPDX-FileCopyrightText: 2025 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# AI-Assisted Project Orchestration Skills

A Claude Code plugin providing skills for AI-assisted project orchestration, following best practices for software development lifecycle, architecture documentation, and quality automation.

## Installation

### Claude Code

In your shell, add the [jrjsmrtn-skills](https://github.com/jrjsmrtn/jrjsmrtn-skills) marketplace, then install the
plugin from it:

```bash
claude plugin marketplace add jrjsmrtn/jrjsmrtn-skills
claude plugin install project-orchestration-skills@jrjsmrtn-skills
```

### Other agents (Copilot CLI, Cursor, Codex, Gemini CLI, Antigravity, opencode, Goose, …)

Use the GitHub CLI (`gh` ≥ 2.90.0). Name your agent with `--agent`; run non-interactively, `gh` defaults to GitHub Copilot:

```
gh skill install jrjsmrtn/project-orchestration-skills --all --agent opencode
```

At project scope, opencode, Copilot, Cursor, Codex, Gemini CLI, Antigravity, Amp, Cline and Warp share `.agents/skills`, so one install serves all of them. `gh skill install --help` lists every `--agent` value.

This repository publishes version tags but no GitHub Releases, so `gh` installs the current `main`, not a tagged version. To get a tagged version, pin it: `gh skill install jrjsmrtn/project-orchestration-skills <skill-name>@v<version>`, for example `setup-adrs@v0.1.50`. Update later with `gh skill update --all`.

`--all` also installs `setup-pre-commit`, a deprecated redirect to `setup-git-hooks`. To pick skills, name them instead of passing `--all`.

For [Mistral Vibe](https://mistral.ai/products/vibe) (not yet in `gh skill`'s host detection), pass `--dir`:

```
gh skill install jrjsmrtn/project-orchestration-skills --dir ~/.vibe/skills
```

## Included Skills

### Project Inception

| Skill | Description |
|-------|-------------|
| **analyze-project** | SPARK methodology analysis for new project inception |
| **bootstrap-project** | Bootstrap a new project with foundational artifacts |
| **setup-adrs** | Create foundational Architecture Decision Records |

### Architecture & Documentation

| Skill | Description |
|-------|-------------|
| **setup-architecture-as-code** | Establish C4 modeling with Structurizr DSL |

### Quality Automation

| Skill | Description |
|-------|-------------|
| **setup-git-hooks** | Configure two-stage git hooks (pre-commit + pre-push) |
| ~~setup-pre-commit~~ | *Deprecated 0.1.29 — renamed to `setup-git-hooks`; stub removed at 0.2.0* |
| **validate-quality-config** | Validate consistency across quality configs |
| **harden-github-actions** | Harden GitHub Actions workflows against supply-chain risk (SHA-pinned actions, least-privilege tokens, verified toolchains). GitHub-specific by design. |
| **harden-gitlab-ci** | Harden GitLab CI/CD pipelines against supply-chain risk (SHA-pinned `include:`/components, job-token allowlist, masked+protected variables, `id_tokens`/OIDC). GitLab-specific by design. |
| **setup-container-security** | Harden container images (digest-pinned bases, verified fetches, non-root runtime, grype/SBOM) |

### Sprint Workflow

| Skill | Description |
|-------|-------------|
| **plan-sprint** | Create sprint plans with backlog and goals |
| **wrapup-sprint** | Complete sprints with retrospective and release |
| **graduate-backlog** | Graduate the in-repo backlog onto a forge tracker (GitHub/GitLab/Forgejo, incl. self-hosted) at a thin-hybrid default, once it outgrows one contributor |

## Usage

After installation, invoke skills using slash commands:

```
/analyze-project
/bootstrap-project
/setup-adrs
/setup-architecture-as-code
/setup-git-hooks
/validate-quality-config
/harden-github-actions
/harden-gitlab-ci
/setup-container-security
/plan-sprint
/wrapup-sprint
/graduate-backlog
```

Or reference them naturally in conversation - Claude will activate the appropriate skill based on context.

## Documentation

Background on how the plugin works, and why, is in [`docs/`](docs/README.md).

## Related Project

This plugin is extracted from the [AI-Assisted Project Orchestration](https://github.com/jrjsmrtn/ai-assisted-project-orchestration) pattern language project, which documents patterns for effective AI-human collaboration in software project management.

## License

MIT

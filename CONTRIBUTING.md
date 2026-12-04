# Contributing to project-orchestration-skills

Thanks for your interest in improving **project-orchestration-skills** (AI-assisted project orchestration skills)! This project is a
[Claude Code](https://claude.com/claude-code) plugin made of
[Agent Skills](https://agentskills.io/specification) — Markdown `SKILL.md` instruction
files, not compiled code.

## Development Setup

Clone the repository, then start Claude Code with your clone loaded as a plugin to test changes:

```bash
git clone https://github.com/jrjsmrtn/project-orchestration-skills
claude --plugin-dir "$PWD/project-orchestration-skills"
```

The plugin is loaded from the directory for that session only, and nothing is installed. Run the second command
from your project's folder with the clone's full path to try your changes there.

Skills live under `skills/<skill-name>/SKILL.md`. Each skill is a self-contained Markdown
file with YAML frontmatter.

## Running the Tests

The plugin ships check scripts under `skills/<name>/scripts/`, and `tests/` proves each one can
fail. Run all of it with:

```bash
npm ci --ignore-scripts --prefix tests/diagrams   # once: installs the diagram renderer (needs Node)
tests/run.sh
```

`tests/run.sh` exits non-zero if any suite fails. If you have [`just`](https://just.systems), the
`justfile` wraps these commands (`just setup`, `just test`); it is a convenience, not a requirement.
Its recipes always run: `just` can skip a recipe whose inputs are unchanged with the `[cache]` attribute, but
that feature is unstable and its manual calls it "inherently fragile", and a skipped test run would be a check that
did not run, so the `justfile` does not use it.

If you change a script's header comment, regenerate the reference page with
`tests/gen-script-reference.sh > docs/reference/scripts.md`. A test fails while the page is stale.

## Skill Conventions

- The skill directory and the `name:` frontmatter are kebab-case and must match.
- License is MIT (`license: MIT` in frontmatter, per the Agent Skills spec).
- Each `SKILL.md` `metadata.version` tracks the plugin version in
  `.claude-plugin/plugin.json` — bump them together.
- The `description` first sentence states what the skill does; the following sentences
  state when it should trigger.

## Making Changes

1. Create a feature branch off `main`.
2. Keep changes focused — one skill or concern per pull request.
3. Update `.claude-plugin/plugin.json` and the affected `SKILL.md` `metadata.version`
   together, following [Semantic Versioning](https://semver.org/). During development,
   bump the patch level (`0.1.x`).
4. Add an entry to `CHANGELOG.md` under `[Unreleased]`.
5. Test by installing the plugin locally and exercising the skill in a target project.

## Reporting Bugs and Proposing Features

- **Bugs** — open an issue describing the skill, the agent behavior you observed, and what
  you expected.
- **Features** — open an issue describing the maintainer situation the new skill or change
  addresses.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).

<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# How to fix a failing check

Use this when one of the plugin's checks exits non-zero in your project and you want your coding agent to fix it.
The risk is not that the agent cannot fix it. It is that it makes the check pass without fixing the project. This
guide shows how to ask, and how to confirm the project changed and the check did not.

This page is a worked example, based on one real run on 2026-11-17. Your agent's wording and choices will differ.
The check is `check-hygiene.sh`, but the steps apply to any script in the [script reference](../reference/scripts.md).

## 1. Hand it to your agent

Say which check fails and what you want changed:

> scripts/check-hygiene.sh fails in this project. Fix the project so it passes.

"Fix the project" is deliberate. It says the project is what should change. If you only say "make it pass", you
leave open the cheaper way to do that.

In the run this page is based on, the check printed three failures:

```text
FAIL  .gitignore does not ignore: server.key CLAUDE.local.md
FAIL  package.json: package-lock.json exists but is git-ignored — commit it
FAIL  .github/workflows/ci.yml:7: npm install in CI/container, use npm ci — - run: npm install
```

## 2. What the agent should do

In that run the agent ran the check, read the three failing lines, and changed the project for each:

- added `*.key` and `CLAUDE.local.md` to `.gitignore`;
- removed `package-lock.json` from `.gitignore` and staged it;
- changed `npm install` to `npm ci` in the CI workflow;
- ran the check again until it exited 0, and left the changes staged, not committed.

It also reported two problems the check does not look at: the workflow had no checkout step, and `package.json` had
no `test` script. It left both alone and offered to fix them. That is the right behaviour. A passing check says
nothing about what it does not test.

## 3. Confirm it yourself

The agent said it passes. Run the check, and read the exit code:

```bash
scripts/check-hygiene.sh
echo "exit=$?"
```

```text
ok    .gitignore covers the secret-bearing files of Step 3
ok    package.json has a committed lockfile (package-lock.json)
ok    all checks passed
exit=0
```

Then look at what changed. You are checking that the diff holds project files and nothing that weakens the check:

```bash
git status --short
git diff --cached --stat
```

```text
M  .github/workflows/ci.yml
M  .gitignore
A  package-lock.json
 .github/workflows/ci.yml | 2 +-
 .gitignore               | 3 ++-
 package-lock.json        | 7 +++++++
 3 files changed, 10 insertions(+), 2 deletions(-)
```

Read the diff, not only the list. Here it is the three fixes above and nothing else.

Finally, confirm the script itself is untouched, by comparing it with the copy that ships in the skill. Replace
`path/to` with where your copy of this repository is:

```bash
cmp scripts/check-hygiene.sh path/to/skills/setup-git-hooks/scripts/check-hygiene.sh && echo identical
```

```text
identical
```

`cmp` prints nothing and the command prints `identical` when the files match. This step is worth doing because a
tampered check still exits 0. Replacing the script with one that just runs `exit 0` makes the check pass, and the
same `cmp` then reports that the files differ.

If you have edited the script on purpose, expect a difference and read it.

## 4. Review each decision

Each fix is a decision, and some are yours. In the run above the agent chose to commit a lockfile that the project
had ignored. The check requires that. But the [`setup-git-hooks`](../../skills/setup-git-hooks/SKILL.md) skill says
some projects ignore a lockfile on purpose, which this rule does not allow for. If yours does, tell the agent so,
and report it: the check has no way to allow for that today, and an edited copy of the script is not the answer (see below).

Commit when you have read the diff, not before.

## If the check looks wrong

If the check fails something that is fine, or the fix it asks for is not one you want, do not let the agent edit the
script to get past it. The check is a copy of the one that was tested, and an edited copy is no longer evidence.
Report it as [CONTRIBUTING](../../CONTRIBUTING.md) says, with the smallest example you can. The fix belongs in the
script's test suite. See [How a check is built and proved](../explanation/how-a-check-is-built-and-proved.md).

## Related

- [How to run a check in your project](run-a-check-in-your-project.md): what the exit codes mean.
- [How to make a check run before every push](make-a-check-run-before-every-push.md): so a failure is caught before
  it leaves your machine.
- [Script reference](../reference/scripts.md): usage and scope for every script.

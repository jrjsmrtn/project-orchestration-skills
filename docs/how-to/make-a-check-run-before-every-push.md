<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# How to make a check run before every push

Use this when you want a check to stop a bad push without anyone remembering to run it. You direct your coding
agent to wire it in, then confirm yourself that it blocks. It takes about ten minutes.

You need a project with a git remote, a hook manager your agent can use (`setup-git-hooks` supports `lefthook` and
`pre-commit`), and a check to run. This guide uses `check-hygiene.sh`, which tests that `.gitignore` covers the
files that hold secrets and, once the project has a stack, that its lockfiles are committed.

This page is a worked example, based on one real run on 2026-11-17. Your agent's wording and choices will differ.

## 1. Ask your agent

Name the check, the hook manager and the proof you want. For example:

> Make the hygiene check run automatically before every git push in this project, using lefthook. Then show me that
> it really blocks a push when something is wrong.

Asking for the proof is the important part. It makes the agent show you a blocked push, not just say it set one up.

## 2. What the agent should do

In the run this page is based on, the agent:

- loaded the [`setup-git-hooks`](../../skills/setup-git-hooks/SKILL.md) skill;
- copied `check-hygiene.sh` into `scripts/`;
- wrote a `lefthook.yml` that runs the check in the pre-push stage, through a small wrapper script;
- ran `lefthook install`, which writes the hook into `.git/hooks/`;
- proved it blocks, using a throwaway clone and a throwaway remote so your real remote was untouched;
- left everything uncommitted and offered to commit it.

It put the check under lefthook's `scripts:` and not `commands:`. The skill warns that lefthook skips `commands:`
gates when you push to a second remote, so a gate there would not run on every push.

## 3. Check it yourself

The agent's demonstration is a claim. Run your own, with a scratch remote so nothing real is pushed.

```bash
git init --bare ../scratch-remote.git
git remote add scratch ../scratch-remote.git
git push scratch main
```

A clean push runs the check and goes through:

```text
ok    .gitignore covers the secret-bearing files of Step 3
ok    all checks passed
 * [new branch]      main -> main
```

Now break something the check watches, commit it, and push again:

```bash
sed -i.bak '/^\*\.key$/d' .gitignore && rm .gitignore.bak
git commit -am "test: loosen gitignore"
git push scratch main
echo "exit=$?"
```

```text
FAIL  .gitignore does not ignore: server.key
error: failed to push some refs to '../scratch-remote.git'
exit=1
```

The push failed, and the remote branch did not move. Confirm that last part directly:

```bash
git --git-dir=../scratch-remote.git log --oneline -1 main
```

It should still show the commit from your clean push. Undo the test commit and remove the scratch remote:

```bash
git revert --no-edit HEAD
git remote remove scratch
```

## What this does not give you

Read these before you rely on it.

- **It checks your working tree, not the commits being pushed.** In the run this page is based on, a commit with a
  broken `.gitignore` was pushed successfully after the file was fixed in the working tree only, without committing.
  Push from a clean tree.
- **`git push --no-verify` skips it.** A push with that flag went through with a broken `.gitignore` and printed
  nothing from the check. Nothing on the server enforces the check until you add CI.
- **A new clone has no hook.** The hook lives in `.git/hooks/`, which is not version-controlled. A fresh clone had
  `lefthook.yml` but no `pre-push` hook until `lefthook install` was run. Ask your agent to put that line in the
  project's `CLAUDE.md`, so the next person or agent sees it.
- **A passing check proves only what it asserts.** The header of `check-hygiene.sh` in the
  [script reference](../reference/scripts.md) lists what it does not check.

## Running it in CI as well

A hook can be skipped and a CI job cannot, so the check belongs in both. The skill that ships each check shows a
CI step for it: for example [`harden-github-actions`](../../skills/harden-github-actions/SKILL.md) shows the pin
check as a job. Ask your agent to add one, and then do what you did above: plant a fault on a throwaway branch and
confirm the job fails. This guide did not run a CI job, so it can't tell you what yours will print.

## Related

- [How to run a check in your project](run-a-check-in-your-project.md): the check on its own, before you wire it in.
- [Script reference](../reference/scripts.md): usage and exit codes for every script.
- [Why the skills ship checks, not just instructions](../explanation/why-checks-fail-instead-of-instruct.md).

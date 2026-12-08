---
description: Split the current work into incremental, reviewable commits
---

Break this work down into incremental commits on top of each other. We don't want anything too small, but we don't want one mega commit either. We want to prioritize each commit shipping incremental work that is reviewable on its own.

Guidance: $ARGUMENTS

First load the `vcs-detect` skill and use the VCS it reports for everything below.

- Group changes by why they were made, using what you know from this session. File boundaries are not the grouping.
- When one file holds changes that belong in different commits, split it by hunk. Never use an interactive command such as `git add -p`. In git, write a patch with the hunks you want and stage it with `git apply --cached`.
- Order the commits so each one leaves the project building, and its tests passing where that is practical to check.
- Write each message with the `caveman-commit` skill.
- Commit only the changes that belong to this work. Leave unrelated changes uncommitted.
- Do not push, and do not rewrite commits that already exist.

Finish with the list of commits you made and anything you left uncommitted.

---
description: Simplification pass over the current diff, aiming for net less code
agent: general
subagent: true
---

Do a pass through this diff and look for any simplification opportunities that result in net less code.

Scope: $ARGUMENTS

If no scope is given, use the uncommitted changes. If there are none, use the current branch against its base.

- We want to avoid overdefensive validations that are already asserted ahead of time or that result in acceptable errors downstream.
- We want to avoid overly generalized functions and small one-time-use helpers.
- We want to avoid tests that are redundant or not valuable enough.

There may be none. If so, just say so and change nothing.

Make the changes yourself. Do not hand this pass to another agent. Keep the behavior the diff was written to deliver.

When you finish, run the checks that cover the files you touched, then report each simplification you made in one line, and the diff stat for the scope before and after the pass so the net reduction is visible.

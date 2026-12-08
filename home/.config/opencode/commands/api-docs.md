---
description: API naming and inline documentation pass over the current diff
agent: general
model: claude-agent/opus
subagent: true
---

Let's do an API and inline documentation pass on all of this diff.

Scope: $ARGUMENTS

If no scope is given, use the uncommitted changes. If there are none, use the current branch against its base.

Make sure it is documented in the idiomatic fashion for its language, as if this were going to be released as public developer documentation. We want high quality, readable, well explained documentation that is not complicated. Avoid em dashes, overuse of semicolons, and jargon.

We also want every new or changed variable, function, class and type name to be idiomatic for the language and consistent with the code around it. When you rename something, update every reference to it.

Make the changes yourself. Do not hand this pass to another agent. Change names and documentation only, not behavior.

When you finish, run the checks that cover the files you touched and list every rename as old name to new name.

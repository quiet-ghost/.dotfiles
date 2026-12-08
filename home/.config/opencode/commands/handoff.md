---
description: Write a handoff prompt for another agent and copy it to the clipboard
---

This plan sounds good. Make me a handoff prompt for another highly capable, trusted agent to work on, as a markdown file. I'll paste it into that agent myself.

Don't be overly defensive. Trust the agent.

Guidance: $ARGUMENTS

The agent starts with none of this conversation. Give it what it cannot find out on its own: the goal and why it matters, the decisions we already made and the reason for each, where the work lives, the constraints, and what done looks like with the check that proves it. Leave out anything it can learn by reading the code.

Do not start the work yourself and do not hand it to a subagent. This command only produces the prompt.

Save it as `/tmp/handoff-<short-name>.md`, copy it to the clipboard with `wl-copy < <file>`, and reply with the file path and one line saying it is on the clipboard.

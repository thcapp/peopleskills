---
description: Run the peopleskills intake on an ask and produce the agent-grade brief only — do NOT build anything.
argument-hint: [your ask]
---

The user's ask: $ARGUMENTS

Run the peopleskills intake on this ask, but STOP after producing the brief — do not dispatch an engineer and do not build.

1. If the ask is ambiguous, ask only the load-bearing questions (max 3) with the AskUserQuestion tool. If it's already clear, ask nothing.
2. Produce the agent-grade brief using exactly this schema, filling every section and making any assumptions explicit:
   `## Context` / `## Task` / `## Constraints` / `## Done when` / `## Out of scope` / `## Pointers`
3. Output the brief inside a single copy-paste code block, then stop. Tell the user they can hand this to any agent.

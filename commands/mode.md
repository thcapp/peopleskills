---
description: Set the peopleskills mode — standard (full loop), quick (skip questions), or off (dormant).
argument-hint: [standard|quick|off]
allowed-tools: Bash
---

Set the peopleskills mode to `$1`.

Valid values are `standard`, `quick`, `off`. If `$1` is empty or not one of those, tell the user the three valid values and stop without changing anything.

Otherwise:
1. Run: `printf '%s' "$1" > "${CLAUDE_PROJECT_DIR:-$PWD}/.peopleskills-mode"`
2. Confirm to the user in one line: "peopleskills mode → `$1`", followed by one sentence describing what that mode does (standard = full loop with skip-when-clear; quick = skip questions except destructive actions; off = dormant).

#!/usr/bin/env bash
# peopleskills SessionStart activation: inject the always-on directive + current mode.
# Fails open: any problem -> emit nothing, exit 0. Never blocks a session.
set -u

# Consume and discard the hook's stdin JSON (we don't need to parse it).
cat >/dev/null 2>&1 || true

mode="standard"
mode_file="${CLAUDE_PROJECT_DIR:-$PWD}/.peopleskills-mode"
if [ -f "$mode_file" ]; then
  m="$(tr -d '[:space:]' < "$mode_file" 2>/dev/null || true)"
  case "$m" in standard|quick|off) mode="$m" ;; esac
fi

# In 'off' mode, inject nothing.
if [ "$mode" = "off" ]; then
  exit 0
fi

# For SessionStart, plain stdout on exit 0 is added as context Claude can
# see and act on — no JSON envelope needed (unlike other hook events, where
# stdout is only written to the debug log, not surfaced to the model).
printf 'peopleskills is active (mode: %s). For any request to build, change, add, fix, or implement something, do NOT start coding: first run the peopleskills loop — ask only the load-bearing clarifying questions (max 3, or none if the ask is already clear), rewrite the ask into an agent-grade brief with the sections Context / Task / Constraints / Done when / Out of scope / Pointers, then dispatch an engineer sub-agent whose prompt is the brief ONLY. In quick mode, skip questions except for destructive or irreversible actions.\n' "$mode"
exit 0

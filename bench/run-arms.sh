#!/usr/bin/env bash
# peopleskills intent-capture benchmark — arm runner.
# For each task in tasks.json, runs two arms headlessly:
#   A (baseline): the agent interprets the vague ask directly.
#   B (peopleskills): the same ask through /peopleskills:spec.
# Both share the same ambient environment; the only difference is peopleskills.
# Outputs land in bench/arms/<id>.{A,B}.txt. Re-runnable; results vary run to run (LLM nondeterminism).
set -u
REPO="/data/code/peopleskills"
TASKS="$REPO/bench/tasks.json"
OUT="$REPO/bench/arms"
mkdir -p "$OUT"
WORK="$(mktemp -d)"; ( cd "$WORK" && git init -q )   # neutral empty project; task context is in the prompt
MAXJ=4

run_arm() {
  local id="$1" arm="$2" prompt="$3"; shift 3
  ( cd "$WORK" && timeout 220 claude "$@" -p "$prompt" ) > "$OUT/$id.$arm.txt" 2>&1
  echo "  done $id.$arm ($(wc -l < "$OUT/$id.$arm.txt")L)"
}

n=$(jq length "$TASKS")
echo "running $n tasks x 2 arms (max $MAXJ concurrent)..."
for i in $(seq 0 $((n-1))); do
  id=$(jq -r ".[$i].id" "$TASKS")
  ctx=$(jq -r ".[$i].context" "$TASKS")
  fuzzy=$(jq -r ".[$i].fuzzy" "$TASKS")
  Aprompt="$ctx

Task: $fuzzy

Before writing any code, state precisely what you will build: the scope, the key decisions and assumptions you are making, and what you will explicitly leave out. Be concrete and brief."
  Bprompt="/peopleskills:spec $ctx  ---  Request: $fuzzy. Assume anything unspecified and make every assumption explicit."
  run_arm "$id" A "$Aprompt" &
  run_arm "$id" B "$Bprompt" --plugin-dir "$REPO" &
  while [ "$(jobs -r | wc -l)" -ge "$MAXJ" ]; do wait -n; done
done
wait
echo "ALL DONE — outputs in $OUT"

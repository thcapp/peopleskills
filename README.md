# peopleskills

Deals with the human so the engineers don't have to.

A Claude Code skill that gives your coding agent people skills: it interviews the human for the few load-bearing details, rewrites the vague ask into a clean agent-grade brief, and hands that brief to an engineer sub-agent that builds in a clean, isolated context. The mess of the meeting stays out front; the engineer gets a clean desk.

## Install

```
/plugin marketplace add thcapp/peopleskills
/plugin install peopleskills@peopleskills
```

For local development, run Claude Code directly against the plugin directory instead:

```
claude --plugin-dir /path/to/peopleskills
```

## What it does

Four steps, run before any code gets written:

1. **Intake** — Decide whether anything needs asking. If the ask is already bounded and unambiguous, skip straight to the brief. Otherwise ask only the load-bearing questions (max 3) — the ones whose answers would actually change what gets built.
2. **Brief** — Synthesize the ask plus any answers into a structured, agent-grade brief (see schema below). Show it to the human in one short beat so they can catch a wrong turn before anything is built.
3. **Handoff** — Dispatch the brief — and nothing else — to an engineer sub-agent. No fuzzy original ask, no intake back-and-forth. The engineer builds in a clean, isolated context.
4. **Delivery** — Present the result back to the human in your own voice: what got built, anything the engineer flagged, any assumption from the brief that turned out to matter.

## The brief

Every brief follows the same six-section schema:

```
## Context
<what already exists — stack, relevant surface area, pointers to the files/dirs that matter>

## Task
<the single concrete objective, imperative and unambiguous>

## Constraints
<must / must-not: no new deps, follow existing patterns, perf/security/style bars>

## Done when
<explicit, checkable acceptance criteria>

## Out of scope
<what NOT to build — the fence that stops over-reach>

## Pointers
<specific files, functions, examples to mirror; anything that saves a search>
```

`Out of scope` and `Done when` carry the most weight — they're exactly what humans tend to omit and what an engineer needs most.

## How it works under the hood

The interview happens on the main thread, using the `AskUserQuestion` tool — never more than three questions, and none at all if the ask was already clear. Once the brief is written, it's handed to an engineer sub-agent as the *entire* prompt: no original ask, no question-and-answer transcript, just the brief. That isolation is the point — the sub-agent builds in a clean context with nothing to second-guess.

Two commands round out the workflow:

- `/peopleskills:spec` — runs intake and produces the brief only, no build. Useful for handing a brief to any agent, not just this one.
- `/peopleskills:mode` — sets the operating mode to `standard` (full loop, skip-when-clear), `quick` (skip questions except for destructive actions), or `off` (dormant).

## License

MIT

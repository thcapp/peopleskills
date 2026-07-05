# bench — does peopleskills actually help?

A small, reproducible, blind-judged benchmark of the one thing peopleskills claims: turning a vague human ask into a brief that captures the user's **true intent**.

**Headline (this run):** across 6 vague asks, peopleskills captured the true intent on **5.0/5** rubric points vs **3.6/5** for the agent reading the vague ask straight, and lifted a 0–100 intent score from **74 → 89**. It ties or slightly loses when the ask is already clear, and occasionally over-specifies. It's a signal from a small N, not a proof.

- **`results.md`** — the write-up: method, per-task numbers, honest reading, limitations, and how to reproduce. **Read this.**
- `tasks.json` — the 6 tasks: vague ask, hidden true intent, 5-point rubric.
- `run-arms.sh` — runs both arms (baseline vs peopleskills) headlessly.
- `arms/` — raw arm outputs. `blind/` — anonymized, order-shuffled pairs + the un-blinding map.
- `aggregate.py` — un-blinds and averages the judge panel → `scores.json`.

The numbers move run to run (LLM nondeterminism) and the judges are themselves models. That's the deal; re-run it and see.

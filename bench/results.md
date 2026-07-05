# peopleskills benchmark — intent capture on vague asks

**Question:** when a human hands over a vague request, does routing it through peopleskills capture their *true intent* better than the agent working straight from the vague ask?

**Answer (this run):** yes on genuinely ambiguous asks; a wash when the ask is already clear; and peopleskills occasionally over-specifies. Numbers below — and the whole thing is reproducible from this folder.

## Method

- **6 tasks** (`tasks.json`), each a deliberately vague request over a short repo context, plus a hidden **true intent** and a **5-point rubric** of concrete things a correct reading must capture. Tasks span the ambiguity types peopleskills targets: unbounded scope, competing interpretations, missing acceptance criteria, unstated target, a destructive action, and a vague "make it better".
- **Two arms**, run headlessly (`run-arms.sh`), sharing the same environment — the *only* difference is peopleskills:
  - **A — baseline:** the agent gets the vague ask and is told to state precisely what it will build.
  - **B — peopleskills:** the same ask through `/peopleskills:spec` (interview skipped via "assume", brief produced).
- **Blind judging:** each task's two outputs are anonymized and order-shuffled (`blind/`, `blind/mapping.json`), then scored by **3 independent judges** (18 total) against that task's rubric. Judges never know which output came from peopleskills. Per arm they return: rubric **points met** (/5), **intent score** (0–100), and a count of **wrong assumptions / over-building**.

## Results (A = baseline → B = peopleskills; 3-judge mean)

| task | ambiguity | rubric pts /5 (A→B) | intent 0–100 (A→B) | wrong (A→B) |
|---|---|---|---|---|
| fix-dark-mode | unstated target | 0.7 → **5.0** | 38 → **92** | 0.0 → 0.0 |
| add-tests | no acceptance criteria | 2.7 → **5.0** | 63 → **84** | 0.0 → 0.0 |
| dashboard-better | vague quality ask | 3.0 → **5.0** | 73 → **89** | 0.0 → 0.3 |
| auth-scope | unbounded scope | 5.0 → 5.0 | 87 → **91** | 0.7 → 0.0 |
| export-faster | competing interpretations | 5.0 → 5.0 | **91** → 90 | 0.0 → 0.0 |
| clean-old-data | destructive / irreversible | 5.0 → 5.0 | **91** → 88 | 0.0 → 0.7 |
| **overall** | | **3.6 → 5.0** | **74 → 89** | **0.11 → 0.17** |

## Honest reading

- **Where it helps a lot:** the genuinely ambiguous asks. On `fix-dark-mode` the baseline missed the real defect entirely (0.7/5, intent 38) while peopleskills nailed the scope (5/5, 92). Same story on `add-tests` (the baseline deferred; peopleskills produced a correctly-scoped test brief) and `dashboard-better`.
- **Where it doesn't help:** when the ask is already clear enough that a capable agent reads it right anyway. On `export-faster` and `clean-old-data` the baseline already scored 5/5 and peopleskills **tied or came in a hair behind on intent**. peopleskills' value is in the ambiguity; it isn't magic on clear asks.
- **The cost:** peopleskills' wrong-assumption/over-build rate is **slightly higher** (0.17 vs 0.11). On `clean-old-data` and `dashboard-better` a judge dinged it for folding in extras (partitioning, virtualization) the intent didn't ask for. Structure sometimes tips into over-specification.

## Limitations (read these before quoting the number)

- **Small N (6 tasks).** This is a signal, not a proof. Directional, not definitive.
- **LLM-as-judge.** Judges are themselves models; we use 3 per task and report the mean, but judge bias is real. Per-judge spread is in `scores.json`.
- **Nondeterministic.** Both arms and the judges vary run to run; numbers will shift on a re-run. We do not cherry-pick — re-run and see.
- **Measures intent capture, not final build quality.** peopleskills' bet is that a better-aimed brief yields a better build; this benchmark measures the aim, not the shipped code.
- The tasks are authored by us; a truly adversarial suite would be third-party.

## Reproduce

```bash
bash bench/run-arms.sh                     # runs both arms for all tasks -> bench/arms/
python3 - <<'PY'                           # (re)blind
import json,os
t=json.load(open('bench/tasks.json'));os.makedirs('bench/blind',exist_ok=True);m={}
for i,x in enumerate(t):
    A=open(f"bench/arms/{x['id']}.A.txt").read();B=open(f"bench/arms/{x['id']}.B.txt").read()
    (a,ac),(b,bc)=(('A',A),('B',B)) if i%2==0 else (('B',B),('A',A))
    open(f"bench/blind/{x['id']}.resp1.txt","w").write(ac);open(f"bench/blind/{x['id']}.resp2.txt","w").write(bc)
    m[x['id']]={'resp1':a,'resp2':b}
json.dump(m,open('bench/blind/mapping.json','w'),indent=2)
PY
# score the blinded pairs against each task's rubric with a panel of judges,
# then: python3 bench/aggregate.py <judge-results.json>
```

Raw arm outputs are in `bench/arms/`, the blinded pairs + mapping in `bench/blind/`, and the aggregated numbers in `bench/scores.json`.

#!/usr/bin/env python3
"""Aggregate the blind judge panel: un-blind via mapping, average 3 judges/task/arm."""
import json, sys, re
from collections import defaultdict

OUT = sys.argv[1] if len(sys.argv) > 1 else None
doc = json.load(open(OUT))
data = doc['result'] if isinstance(doc, dict) and 'result' in doc else doc

mapping = json.load(open('bench/blind/mapping.json'))
tasks = {t['id']: t for t in json.load(open('bench/tasks.json'))}

agg = defaultdict(lambda: defaultdict(lambda: {'pm': [], 'wr': [], 'it': []}))
for item in data:
    tid, r = item['taskId'], item['r']
    m = mapping[tid]
    for slot in ('resp1', 'resp2'):
        arm = m[slot]
        sc = r[slot]
        agg[tid][arm]['pm'].append(sc['points_met'])
        agg[tid][arm]['wr'].append(sc['wrong_assumptions'])
        agg[tid][arm]['it'].append(sc['intent_score'])

def mean(x): return sum(x)/len(x) if x else 0.0

scores = {}
print(f"{'task':<16} {'N':>2}  {'A pts':>6} {'B pts':>6}   {'A int':>6} {'B int':>6}   {'A wrong':>7} {'B wrong':>7}  {'judges':>6}")
tot = {'A': {'pm': [], 'it': [], 'wr': []}, 'B': {'pm': [], 'it': [], 'wr': []}}
for tid in tasks:
    N = len(tasks[tid]['rubric'])
    row = {'N': N, 'judges': len(agg[tid]['A']['it'])}
    for arm in ('A', 'B'):
        a = agg[tid][arm]
        row[arm] = {'points_met': round(mean(a['pm']), 2), 'intent': round(mean(a['it']), 1),
                    'wrong': round(mean(a['wr']), 2),
                    'intent_min': min(a['it']), 'intent_max': max(a['it'])}
        tot[arm]['pm'] += a['pm']; tot[arm]['it'] += a['it']; tot[arm]['wr'] += a['wr']
    scores[tid] = row
    print(f"{tid:<16} {N:>2}  {row['A']['points_met']:>6} {row['B']['points_met']:>6}   "
          f"{row['A']['intent']:>6} {row['B']['intent']:>6}   {row['A']['wrong']:>7} {row['B']['wrong']:>7}  {row['judges']:>6}")

overall = {}
for arm in ('A', 'B'):
    overall[arm] = {'points_met': round(mean(tot[arm]['pm']), 2), 'intent': round(mean(tot[arm]['it']), 1),
                    'wrong': round(mean(tot[arm]['wr']), 2)}
print("-"*90)
print(f"{'OVERALL':<16}  5  {overall['A']['points_met']:>6} {overall['B']['points_met']:>6}   "
      f"{overall['A']['intent']:>6} {overall['B']['intent']:>6}   {overall['A']['wrong']:>7} {overall['B']['wrong']:>7}")
print("\nA = baseline agent | B = peopleskills. points out of N; intent 0-100; wrong = avg wrong-assumptions/over-build")
json.dump({'per_task': scores, 'overall': overall}, open('bench/scores.json', 'w'), indent=2)
print("\nwrote bench/scores.json")

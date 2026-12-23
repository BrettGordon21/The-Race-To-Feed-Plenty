#!/usr/bin/env python3
"""Verify the reported game victory and exported final save, not real-world feasibility."""
import argparse, json, math, pathlib
p=argparse.ArgumentParser()
p.add_argument("report",type=pathlib.Path)
p.add_argument("save",type=pathlib.Path)
args=p.parse_args()
r=json.loads(args.report.read_text())
s=json.loads(args.save.read_text())
assert r["start_day"]==0 and r["initial_sites"]==0
assert r["samples"][0]["population"]==40000
assert r["first_target_day"]>0
assert r["victory"] is True and r["maximum_sustainable_goal_days"]>=36500
assert not r["invariant_issues"]
assert s["day"]==r["end_day"] and s["goal"]>=36500 and s["longest_goal"]>=36500
assert s["disasters"] is True
last=r["samples"][-1]
assert last["day"]==r["end_day"]
assert last["population"]>=8e9 and min(last[k] for k in ("food","water","power"))>=.999
assert last["poverty"]<.03
start=last["day"]-last["goal_days"]+1
samples=[a for a in r["samples"] if a["day"]>=start]
assert samples
for a in samples:
    assert a["goal_days"]==a["day"]-start+1
    assert a["population"]>=8e9 and min(a[k] for k in ("food","water","power"))>=.999 and a["poverty"]<.03
assert all(math.isfinite(v) and v>=-.001 for reg in s["regions"] for v in reg["inventory"].values())
accounts=s["accounts"]
tol=max(.0001,abs(s["cash"])*1e-9)
assert abs(sum(accounts.values()))<=tol and abs(accounts["Cash"]-s["cash"])<=tol
print(f"PASS: final save and report agree at day {s['day']}, {s['goal']} qualifying days.")
print(f"PASS: {len(samples)} sampled records during the streak, all qualifying; daily streak computed by the running engine.")
print(f"PASS: disasters enabled, all inventory nonnegative within tolerance, public accounts balanced within {tol:.6f} million.")

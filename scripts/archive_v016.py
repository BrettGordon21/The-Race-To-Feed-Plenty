"""Independently reread all completed worlds before publishing an evidence ZIP."""
import csv
import io
import json
import sys
import zipfile
from pathlib import Path
from endurance_v016 import cases, verify


def archive(root, destination):
    if not __debug__:
        raise RuntimeError("Enable Python assertions for the evidence audit")
    plan = json.loads((root / "plan.json").read_bytes())
    summary = json.loads((root / "summary.json").read_bytes())
    assert plan["jobs"] == list(map(list, cases()))
    assert len(summary) == 92
    table = io.StringIO()
    rows = csv.writer(table)
    rows.writerow(["world", "years", "policy", "seed", "population", "missed_days", "campaign"])
    temporary = destination.with_suffix(".partial")
    with zipfile.ZipFile(temporary, "x", zipfile.ZIP_DEFLATED) as bundle:
        for filename in ("plan.json", "summary.json"):
            bundle.write(root / filename, filename)
        for job in cases():
            name = job[0]
            folder = root / name
            result = verify(folder, job)
            assert result == summary[name] == json.loads((folder / "verified.json").read_bytes()), name
            assert all(0 <= count <= result["missed"] for count in result["reasons"]), name
            rows.writerow([name] + [result[k] for k in ("years", "policy", "seed", "population", "missed", "result")])
            for filename in ["verified.json", *result["hashes"]]:
                bundle.write(folder / filename, name + "/" + filename)
        bundle.writestr("results.csv", table.getvalue())
    with zipfile.ZipFile(temporary) as bundle:
        assert bundle.testzip() is None
    temporary.replace(destination)


if __name__ == "__main__":
    archive(*map(Path, sys.argv[1:]))

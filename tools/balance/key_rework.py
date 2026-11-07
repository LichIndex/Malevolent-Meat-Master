"""v0.8.6: keystone reworks re-tested across the 60-build pool (seed 601, 30 fps), against the
keystone screen's runs (pool_keys_p083): the same builds, seeds and controls, so only the reworked
keystone's runs are new.

    python3 tools/balance/key_rework.py run proposals/x.json tag
    python3 tools/balance/key_rework.py report tag

A proposal: {"keystones": {id: {"lines": [...], "mechanics": {...}}}} (the lab's overrides).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import pool_builds as P  # noqa: E402
import pool_items as I  # noqa: E402
from labcore import run_jobs, save_rows  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"


def run(prop_path: str, tag: str) -> None:
    L.FPS = "30"
    prop = json.loads(Path(prop_path).read_text())
    state = P.load()
    pl = I.plan("keys", state)
    jobs = []
    for (bid, v), (kit, _) in pl.items():
        if not v.startswith("key~") or v.split("~")[1] not in prop["keystones"]:
            continue
        j = I._j(tag, bid, v, kit, state["builds"][bid], 601)
        j["overrides"] = prop
        jobs.append(j)
    print(f"{tag} keys rework: {len(jobs)} runs at 30 fps")
    save_rows(run_jobs(jobs, f"key_rework_{tag}"), RESULTS / f"key_rework_{tag}_runs.csv")


def report(tag: str) -> pd.DataFrame:
    state = P.load()
    pl = I.plan("keys", state)
    old = I._read("keys", "p083")
    old = old[old["seed"] == "601"].set_index(["build", "variant"])["threat"]
    d = pd.read_csv(RESULTS / f"key_rework_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    rows = []
    for _, r in d.iterrows():
        ctl = pl[(r["build"], r["variant"])][1] or "base"
        c = old.get((r["build"], ctl))
        o = old.get((r["build"], r["variant"]))
        if c is None:
            continue
        rows.append(dict(item=r["variant"].split("~")[1], build=r["build"], new_own=r["threat"] - c,
                         old_own=(o - c) if o is not None else None))
    g = pd.DataFrame(rows)
    s = g.groupby("item").agg(old_mean=("old_own", "mean"), new_mean=("new_own", "mean"),
                              old_helps=("old_own", lambda x: int((x >= 0.3).sum())),
                              new_helps=("new_own", lambda x: int((x >= 0.3).sum())), new_max=("new_own", "max"), tried=("new_own", "size"))
    s.to_csv(RESULTS / f"key_rework_{tag}.csv")
    print(s.round(2).to_string())
    return s


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2], sys.argv[3])
    else:
        report(sys.argv[2])

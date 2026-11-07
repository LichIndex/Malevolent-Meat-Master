"""v0.8.2: tables for the rework proposal from rework_lab.py's runs.

    python3 tools/balance/rework_report.py exo r082      # reworked exotics: old vs new gain and own share
    python3 tools/balance/rework_report.py pools pools082
    python3 tools/balance/rework_report.py drop drop082
    python3 tools/balance/rework_report.py affix aff082
    python3 tools/balance/rework_report.py lanes ventr90
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import builds as B  # noqa: E402

R = Path(__file__).resolve().parent / "results"


def _rows(tag: str, file_tag: str = "") -> pd.DataFrame:
    rows = pd.read_csv(R / f"rework_{file_tag or tag}_runs.csv")
    rows = rows[rows["id"].str.startswith(f"{tag}_")].copy()
    rows["name"] = rows["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.rsplit("_", n=1).str[0]
    rows["build"] = rows["name"].str.split("__").str[0]
    rows["what"] = rows["name"].str.split("__", n=1).str[1]
    return rows


def _x081_refs():
    runs = pd.read_csv(R / "exotic_builds_x081b_runs.csv")
    runs["build"] = runs["id"].str.split("__").str[0].str.replace("x081b_", "", n=1, regex=False)
    base = runs[runs["id"].str.contains("__base_")].set_index(["build", "seed"])["threat"]
    ctl = pd.read_csv(R / "exotic_builds_x081b_controls.csv")
    ctl["key"] = ctl["id"].str.replace("x081bc_", "", n=1, regex=False).str.rsplit("_", n=1).str[0]
    cmap = ctl.set_index(["key", "seed"])["threat"]
    return base, cmap


def exo(tag: str) -> pd.DataFrame:
    lanes = json.loads((R / "exotic_lanes.json").read_text())
    base, cmap = _x081_refs()
    old = pd.read_csv(R / "exotic_builds_x081b_all.csv")
    rows = pd.read_csv(R / f"rework_{tag}_runs.csv")
    rows = rows[rows["id"].str.startswith(f"{tag}_")].copy()
    rows["build"] = rows["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    rows["exotic"] = rows["id"].str.split("__").str[1]
    rows["how"] = rows["id"].str.split("__").str[2].str.rsplit("_", n=1).str[0]
    out = []
    for (b, ex, how), g in rows.groupby(["build", "exotic", "how"]):
        spec = B.BUILDS[b]
        slot = ex.split("_")[2]
        lane = lanes.get(ex, "")
        same = (spec["mod"] == lane) if slot == "tankmod" else (spec["lanes"].get(slot) == lane)
        gains, owns = [], []
        for _, r in g.iterrows():
            bs = base.get((b, r["seed"]))
            ref = bs if same else cmap.get((f"{b}+{slot}_{lane}", r["seed"]), float("nan"))
            gains.append(r["threat"] - bs)
            owns.append(r["threat"] - ref)
        o = old[(old["exotic"] == ex) & (old["build"] == b) & (old["how"] == how)]
        out.append({"exotic": ex, "build": b, "how": how, "old_gain": float(o["gain"].iloc[0]) if len(o) else float("nan"),
                    "old_own": float(o["own"].iloc[0]) if len(o) else float("nan"),
                    "new_gain": sum(gains) / len(gains), "new_own": sum(owns) / len(owns)})
    df = pd.DataFrame(out)
    df.to_csv(R / f"rework_{tag}_exo.csv", index=False)
    return df


def alt(tag: str, file_tag: str = "") -> pd.DataFrame:
    """The alt builds: each Rad / Fryer exotic as it is and (R) reworked, against the alt build's own refs."""
    lanes = json.loads((R / "exotic_lanes.json").read_text())
    import rework_lab as RL
    rows = _rows(tag, file_tag)
    base = rows[rows["what"] == "base"].set_index(["build", "seed"])["threat"]
    ctl = rows[rows["what"].str.startswith("ctl_")].copy()
    ctl["key"] = ctl["what"].str.replace("ctl_", "", n=1)
    cmap = ctl.set_index(["build", "key", "seed"])["threat"]
    var = rows[~rows["what"].isin(["base"]) & ~rows["what"].str.startswith("ctl_")].copy()
    var["exotic"] = var["what"].str.split("__").str[0]
    var["how"] = var["what"].str.split("__").str[1]
    out = []
    for (b, ex, how), g in var.groupby(["build", "exotic", "how"]):
        spec = RL.ALT[b]
        slot = ex.split("_")[2]
        lane = lanes.get(ex, "")
        same = (spec["mod"] == lane) if slot == "tankmod" else (spec["lanes"].get(slot) == lane)
        gains, owns = [], []
        for _, r in g.iterrows():
            bs = base.get((b, r["seed"]))
            ref = bs if same else cmap.get((b, f"{slot}_{lane}", r["seed"]), float("nan"))
            gains.append(r["threat"] - bs)
            owns.append(r["threat"] - ref)
        out.append({"exotic": ex, "build": b, "how": how, "gain": sum(gains) / len(gains), "own": sum(owns) / len(owns)})
    df = pd.DataFrame(out)
    df.to_csv(R / f"rework_{tag}_alt.csv", index=False)
    return df


def paired(tag: str, base_what: str = "base") -> pd.DataFrame:
    rows = _rows(tag)
    out = []
    for b, g in rows.groupby("build"):
        bs = g[g["what"].str.endswith(base_what)]
        for what, v in g.groupby("what"):
            if what.endswith(base_what):
                continue
            key = what.rsplit("__", 1)[0] if "__" in what else ""
            ref = bs[bs["what"] == (key + "__" + base_what if key else base_what)] if key else bs
            if ref.empty:
                ref = bs
            m = v.merge(ref[["seed", "threat"]], on="seed", suffixes=("", "_b"))
            out.append({"build": b, "what": what, "gain": (m["threat"] - m["threat_b"]).mean()})
    return pd.DataFrame(out)


def main(argv):
    cmd, tag = argv[1], argv[2]
    pd.set_option("display.width", 250)
    if cmd == "exo":
        df = exo(tag)
        best = df.sort_values("new_gain", ascending=False).drop_duplicates("exotic")
        print(best.round(2).to_string(index=False))
        a = alt(tag + "a", tag)
        print(a.round(2).to_string(index=False))
    elif cmd == "pools":
        rows = _rows(tag)
        rows["dest"] = rows["what"].str.split("__").str[0]
        rows["v"] = rows["what"].str.split("__").str[1]
        base = rows[rows["v"] == "base"].set_index(["build", "dest", "seed"])["threat"]
        var = rows[rows["v"] != "base"].copy()
        var["gain"] = var.apply(lambda r: r["threat"] - base.get((r["build"], r["dest"], r["seed"])), axis=1)
        p = var.groupby(["build", "v"])["gain"].mean().unstack().round(2)
        print(p.to_string())
        print(p.describe().round(2).to_string())
    elif cmd == "drop":
        rows = _rows(tag)
        base = rows[rows["what"] == "drop_base"].set_index(["build", "seed"])["threat"]
        var = rows[rows["what"] != "drop_base"].copy()
        var["worth"] = var.apply(lambda r: base.get((r["build"], r["seed"])) - r["threat"], axis=1)
        p = var.groupby(["build", "what"])["worth"].mean().unstack().round(2)
        print(p.to_string())
        print(p.mean().round(2).to_string())
    elif cmd == "affix":
        rows = _rows(tag)
        base = rows[rows["what"] == "base"].set_index(["build", "seed"])["threat"]
        var = rows[rows["what"] != "base"].copy()
        var["gain"] = var.apply(lambda r: r["threat"] - base.get((r["build"], r["seed"])), axis=1)
        p = var.groupby(["build", "what"])["gain"].mean().unstack().round(2)
        print(p.to_string())
        print(p.agg(["mean", "median"]).round(2).to_string())
        print("helps (>=0.3):", (p >= 0.3).sum().to_dict())
    elif cmd == "lanes":
        rows = _rows(tag)
        p = rows.groupby(["build", "what"])["threat"].mean().unstack().round(2)
        p["lane_now"] = p.get("lane") - p["cur"] if "lane" in p else float("nan")
        p["lane_after"] = p.get("laneR") - p["cur"] if "laneR" in p else float("nan")
        p["cost_to_vent_builds"] = p["curR"] - p["cur"]
        print(p.round(2).to_string())


if __name__ == "__main__":
    main(sys.argv)

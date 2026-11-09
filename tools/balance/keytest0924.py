"""v0.9.24 (the parts): the keystone fixes the report proposes, measured. Edits the keystone .tres files
in place (restored afterwards), then runs every state build with each keystone its style can wear
(relab0924's KEYS, the set-slot rule applied) on seeds 601-602 under RULES; Flashpoint builds also run
with FLASHPOINT_MULT at the proposed value. Worth = that run minus the build's no-keystone run from the
confirmation lab (lab0924_<conf>_all_runs.csv, variant nokey, or base for a keyless build).
    python3 tools/balance/keytest0924.py run TAG [conf_tag] [proposal.json]
    python3 tools/balance/keytest0924.py report TAG [conf_tag]
"""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parent))
import labcore as L  # noqa: E402
import builds as B  # noqa: E402
import relab0924 as R  # noqa: E402
import pool_builds as P  # noqa: E402
import confirm0924 as C  # noqa: E402
from labcore import job, run_jobs, save_rows  # noqa: E402
RESULTS = Path(__file__).resolve().parent / "results"
ROOT = Path(__file__).resolve().parent.parent.parent
KEYS_DIR = ROOT / "content" / "keystones"
SEEDS = (601, 602)
# the proposal: field -> value per keystone file
TWEAKS = {
    "afterburner": {"afterburner": "1.5"},
    "backdraft_ring": {"ring_radius": "450.0", "amount_1": "0.15"},
    "blood_line": {"amount_1": "0.3", "blood_line": "90"},
    "double_distill": {"amount_1": "1.6", "unit_cost": "1.25"},
    "fever_grip": {"fever": "1.0"},
}
FLASH = 1.6
if len(sys.argv) > 3 and sys.argv[1] == "run":            # a proposal file: {"tweaks": {...}, "flash": 1.6}
    _p = json.loads(Path(sys.argv[3]).read_text())
    TWEAKS = _p.get("tweaks", TWEAKS)
    FLASH = float(_p.get("flash", FLASH))


def _apply() -> dict:
    saved = {}
    for k, fields in TWEAKS.items():
        p = KEYS_DIR / f"{k}.tres"
        src = p.read_text()
        saved[p] = src
        for f, v in fields.items():
            src, n = re.subn(rf"^{f} = .*$", f"{f} = {v}", src, flags=re.M)
            assert n == 1, (k, f)
        p.write_text(src)
    return saved


def _restore(saved: dict) -> None:
    for p, src in saved.items():
        p.write_text(src)


def run(tag: str) -> None:
    L.FPS = "30"
    jobs = []
    rules = json.loads(json.dumps(R.RULES))
    flash_rules = json.loads(json.dumps(R.RULES))
    flash_rules["rules"]["FLASHPOINT_MULT"] = FLASH
    for bid, spec in C.specs().items():
        s = dict(spec, key=list(spec["key"]) if spec["key"] else None)
        tried = set()
        for name, vs, _ in R.variants("key", s):
            if not name.startswith("key_") or name == "key_none":
                continue
            k = name[4:]
            if k not in TWEAKS:
                continue
            tried.add(k)
            for seed in SEEDS:
                j = job(f"{tag}_{bid}__{name}_{seed}", P.kit(vs), seed, dest=spec["dest"], cap=C.X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": name})
                j["overrides"] = rules
                jobs.append(j)
        if spec["key"] and spec["key"][1] in TWEAKS:                       # the build's own keystone, fixed
            for seed in SEEDS:
                j = job(f"{tag}_{bid}__key_{spec['key'][1]}_{seed}", P.kit(spec), seed, dest=spec["dest"], cap=C.X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": "key_" + spec["key"][1]})
                j["overrides"] = rules
                jobs.append(j)
        if spec["key"] and spec["key"][1] == "flashpoint":
            for seed in SEEDS:
                j = job(f"{tag}_{bid}__flash_{seed}", P.kit(spec), seed, dest=spec["dest"], cap=C.X.CAP, start_threat=B.START_THREAT,
                        upgrades={"workbench": 8}, tags={"build": bid, "variant": "flash"})
                j["overrides"] = flash_rules
                jobs.append(j)
    print(f"{tag}: {len(jobs)} runs at 30 fps")
    saved = _apply()
    try:
        rows = run_jobs(jobs, f"keytest_{tag}")
    finally:
        _restore(saved)
    save_rows(rows, RESULTS / f"keytest_{tag}_runs.csv")


def report(tag: str, conf: str = "c1") -> None:
    d = pd.read_csv(RESULTS / f"keytest_{tag}_runs.csv")
    d["build"] = d["id"].str.replace(f"{tag}_", "", n=1, regex=False).str.split("__").str[0]
    d["variant"] = d["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    d["seed"] = d["id"].str.rsplit("_", n=1).str[1]
    c = pd.read_csv(RESULTS / f"lab0924_{conf}_all_runs.csv")
    c["build"] = c["id"].str.replace(f"{conf}_", "", n=1, regex=False).str.split("__").str[0]
    c["variant"] = c["id"].str.split("__").str[1].str.rsplit("_", n=1).str[0]
    c["seed"] = c["id"].str.rsplit("_", n=1).str[1]
    sp = C.specs()
    rows = []
    for (bid, v), g in d.groupby(["build", "variant"]):
        ref_v = "nokey" if sp[bid]["key"] else "base"
        ref = c[(c["build"] == bid) & (c["variant"] == ref_v)].set_index("seed")["threat"]
        worth = sum(float(r["threat"]) - float(ref[str(r["seed"])]) for _, r in g.iterrows()) / len(g)
        rows.append(dict(build=bid, arch=sp[bid]["arch"], key=v[4:] if v.startswith("key_") else "flashpoint@%.1f" % FLASH, worth=round(worth, 2),
                         own=bool(sp[bid]["key"] and sp[bid]["key"][1] == (v[4:] if v.startswith("key_") else "flashpoint"))))
    df = pd.DataFrame(rows)
    with pd.option_context("display.width", 200, "display.max_rows", 200):
        print(df.groupby("key")["worth"].agg(["mean", "min", "max", "count"]).round(2).to_string())
        print()
        print(df.groupby(["key", "arch"])["worth"].mean().round(2).unstack().to_string())
        print("\nown keystone, fixed:")
        print(df[df["own"]].sort_values("key").to_string(index=False))
    df.to_csv(RESULTS / f"keytest_{tag}.csv", index=False)


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run(sys.argv[2])
    else:
        report(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "c1")

"""Shared plumbing for the balance lab: content tables, build specs and a
parallel runner that drives dev/balance_lab.tscn in headless Godot.

Builds are plain dicts in the job format documented in dev/balance_lab.gd.
"""
from __future__ import annotations

import csv
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]          # the Godot project
GODOT = os.environ.get("GODOT", "/opt/godot/Godot_v4.7.2-stable_linux.x86_64")
PROCS = int(os.environ.get("LAB_PROCS", str(max(1, (os.cpu_count() or 2)))))
WORK = Path(os.environ.get("LAB_WORK", ROOT / "tools" / "balance" / "work"))
FPS = os.environ.get("LAB_FPS", "60")                # v0.6: the sim's fixed frame rate (30 halves wall time; see BALANCE_LAB.md)

SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
FUELS = ["fuel_lard", "fuel_napalm", "fuel_thermite", "fuel_ion", "fuel_hooch", "fuel_rad", "fuel_fryer"]
SHORT = {f: f.replace("fuel_", "") for f in FUELS}
DESTS = ["outskirts", "rust_flats", "glow_crater", "sewer_delta"]
THREAT_INTERVAL = 30.0


# ----------------------------------------------------------------------- content
_content = None


def content() -> dict:
    """Live game tables, dumped from Godot so the generator never drifts from the game."""
    global _content
    if _content is None:
        WORK.mkdir(parents=True, exist_ok=True)
        path = WORK / "content.json"
        subprocess.run([GODOT, "--headless", "--path", str(ROOT), "res://dev/balance_lab.tscn", "--",
                        f"dump={path}"], check=True, capture_output=True)
        _content = json.loads(path.read_text())
    return _content


def part(base: str) -> dict:
    c = content()
    return c["parts"].get(base) or c["set_pieces"][base]


def growth(dest: str) -> dict:
    return content()["destinations"][dest]["growth"]


# ----------------------------------------------------------------------- builds
def item(base, quality=2, affixes=(), behavior=""):
    return [base, int(quality), [list(a) for a in affixes], behavior or ""]


def build(parts: dict, tanks: list, stills: dict | None = None, armor="armor_tire") -> dict:
    """parts: slot -> item(); tanks: [fuel or (fuel, mod_item)]; stills: fuel -> [level, tank_level, attach]."""
    tk = []
    for t in tanks:
        if isinstance(t, str):
            tk.append([t, None])
        else:
            tk.append([t[0], t[1]])
    st = {}
    for t in tk:
        st[t[0]] = list((stills or {}).get(t[0], [5, 4, []]))
    return {"parts": parts, "tanks": tk, "stills": st, "armor": armor}


def job(jid: str, b: dict, seed: int, dest="outskirts", dial=0, cap=900.0, extract_at=0.0, bot=None, tags=None,
        start_threat=0.0, gauntlet=False, upgrades=None) -> dict:
    """cap is in seconds of run clock; a run that starts at start_threat starts its clock there."""
    j = dict(b)
    j.update({"id": jid, "seed": int(seed), "dest": dest, "dial": int(dial), "cap": float(cap),
              "extract_at": float(extract_at)})
    if start_threat:
        j["start_threat"] = float(start_threat)
    if gauntlet:
        j["gauntlet"] = True
    if upgrades:
        j["upgrades"] = dict(upgrades)
    if bot:
        j["bot"] = bot
    if tags:
        j["tags"] = tags
    return j


# ----------------------------------------------------------------------- runner
def run_jobs(jobs: list, name: str, procs: int = PROCS, quiet=False) -> list[dict]:
    """Runs jobs across `procs` Godot processes; returns the result rows (dicts).
    Re-running the same name resumes: finished ids are skipped."""
    WORK.mkdir(parents=True, exist_ok=True)
    # longest-looking first so the processes finish together
    order = sorted(range(len(jobs)), key=lambda i: -float(jobs[i].get("cap", 900)))
    chunks = [[] for _ in range(procs)]
    for k, i in enumerate(order):
        chunks[k % procs].append(jobs[i])
    running = []
    t0 = time.time()
    for k, ch in enumerate(chunks):
        if not ch:
            continue
        jp = WORK / f"{name}.jobs{k}.json"
        op = WORK / f"{name}.part{k}.csv"
        jp.write_text(json.dumps(ch))
        log = open(WORK / f"{name}.log{k}.txt", "a")
        cmd = [GODOT, "--headless", "--path", str(ROOT), "--fixed-fps", FPS, "res://dev/balance_lab.tscn", "--",
               f"jobs={jp}", f"out={op}", f"save=user://lab_save_{name}_{k}.json"]
        running.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), op, len(ch)))
    while any(p.poll() is None for p, _, _ in running):
        time.sleep(5)
        if not quiet:
            done = sum(_count_rows(op) for _, op, _ in running)
            print(f"\r  {name}: {done}/{len(jobs)} runs, {time.time() - t0:.0f}s", end="", flush=True)
    if not quiet:
        print()
    rows = []
    for _, op, _ in running:
        if op.exists():
            with open(op) as f:
                rows.extend(csv.DictReader(f))
    by_id = {j["id"]: j for j in jobs}
    out = []
    for r in rows:
        if r["id"] not in by_id:
            continue
        for k in ("time", "threat", "uptime", "dry", "cooling", "flow"):
            r[k] = float(r[k])
        for k in ("seed", "dial", "kills", "raw", "scrap", "bits", "chem", "salvage", "swaps", "peak_enemies",
                  "cone", "range", "peak_dps", "wall_ms", "mutagen", "mutators", "sal_t4", "sal_keys", "sal_sets", "fried"):
            if k in r and r[k] not in (None, ""):
                r[k] = int(float(r[k]))
        r["tags"] = by_id[r["id"]].get("tags", {})
        out.append(r)
    missing = len(jobs) - len(out)
    if missing:
        print(f"  warning: {missing} jobs produced no row (see {WORK}/{name}.log*.txt)", file=sys.stderr)
    return out


def _count_rows(path: Path) -> int:
    if not path.exists():
        return 0
    with open(path) as f:
        return max(0, sum(1 for _ in f) - 1)


def save_rows(rows: list[dict], path: Path) -> None:
    if not rows:
        return
    keys = [k for k in rows[0].keys() if k != "tags"]
    tag_keys = sorted({k for r in rows for k in r.get("tags", {})})
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(keys + tag_keys)
        for r in rows:
            w.writerow([r[k] for k in keys] + [r.get("tags", {}).get(k, "") for k in tag_keys])

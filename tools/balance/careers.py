"""Long-play bots: every strategy in dev/progression_lab.gd plays a full
career from a fresh save, several seeds each, in parallel headless Godot
processes. Rows land in tools/balance/results/careers.csv.

    python3 tools/balance/careers.py                 # all strategies, 2 seeds, 80 runs
    python3 tools/balance/careers.py 120 3           # 120 runs, 3 seeds
"""
from __future__ import annotations

import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from labcore import GODOT, PROCS, ROOT, WORK  # noqa: E402

RESULTS = Path(__file__).resolve().parent / "results"
STRATEGIES = ["lard_grease", "thermite_foundry", "ion_tesla", "napalm_glacier", "hooch_hellmouth", "three_tanks",
              "min_maxer"]


def main(argv):
    runs = int(argv[1]) if len(argv) > 1 else 80
    seeds = int(argv[2]) if len(argv) > 2 else 2
    WORK.mkdir(parents=True, exist_ok=True)
    RESULTS.mkdir(parents=True, exist_ok=True)
    todo = [(s, k + 1) for k in range(seeds) for s in STRATEGIES]
    running = []
    outs = []
    t0 = time.time()
    while todo or running:
        while todo and len(running) < PROCS:
            strat, seed = todo.pop(0)
            out = WORK / f"career_{strat}_{seed}.csv"
            outs.append(out)
            if out.exists() and len(out.read_text().splitlines()) - 1 >= runs:
                continue                                  # finished in an earlier call

            log = open(WORK / f"career_{strat}_{seed}.log", "w")
            cmd = [GODOT, "--headless", "--path", str(ROOT), "--fixed-fps", "60", "res://dev/progression_lab.tscn", "--",
                   f"strategy={strat}", f"seed={seed}", f"runs={runs}", f"out={out}",
                   f"save=user://career_{strat}_{seed}.json"]
            running.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), strat, seed))
        time.sleep(5)
        still = []
        for p, strat, seed in running:
            if p.poll() is None:
                still.append((p, strat, seed))
            else:
                print(f"  career {strat} seed {seed} finished ({time.time() - t0:.0f}s)", flush=True)
        running = still
    # merge
    lines = []
    for o in outs:
        if o.exists():
            rows = o.read_text().splitlines()
            if not lines:
                lines.append(rows[0])
            lines.extend(rows[1:])
    (RESULTS / "careers.csv").write_text("\n".join(lines) + "\n")
    print(f"careers: {len(lines) - 1} rows -> {RESULTS / 'careers.csv'}")


if __name__ == "__main__":
    main(sys.argv)

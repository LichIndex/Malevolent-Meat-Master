"""Jobs for the pile dump: every ad's finished kit, bare and with its seven mutations."""
import json, sys, os
os.environ.setdefault("GODOT", os.path.expanduser("~/godot/Godot_v4.7.2-stable_linux.x86_64"))
sys.path.insert(0, "/home/claude/mmm2/tools/balance")
import score0986 as S
picks = json.loads((S.RESULTS / "score0986_best_muts.json").read_text())
js = []
for a in S.ads().values():
    j = S.job("full", a, 1, muts=S.full_muts(a, picks)); j["ad"] = a["id"]; j["muts"] = picks[a["id"]]
    j["set"] = a.get("set", ""); j["key"] = (a.get("key") or ["", ""])[1]; j["exo"] = (a.get("upgrade") or {}).get("exotic", ""); j["arch"] = a["arch"]; j["lanes"] = a["lanes"]; j["fuels"] = a["fuels"]; j["aff"] = a["aff"]
    js.append(j)
json.dump(js, open("/home/claude/combo/piles/jobs.json", "w"))
print(len(js), list(js[0].keys()))

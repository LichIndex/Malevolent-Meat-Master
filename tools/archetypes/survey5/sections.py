# The fifth archetype survey: the Blanket's kit (sections A to C) and what the lab found when it built the Stacker (section D).
import sys
sys.path.insert(0, "/home/claude/arche")
sys.path.insert(0, "/home/claude/arche/survey5")
import data5 as J
from sections_abc import ABC, o

ABC[0]["qs"][0]["ctx"] = "A Blanket sweeps without a pause. The lab found (section D) that the Stacker's gun ran out of fuel long before it ran out of heat room."

D = {"id": "D", "title": "The Stacker in the lab", "chip": "Lab", "label": "What the lab found",
 "intro": ["You chose to build each kit in the lab as it is agreed. The Stacker's is built and flown against today's Hellmouth builds. Nothing is released and nothing in the game has changed. Every number here is for your review; the sheet's Stacker lab tab has all of them."],
 "today": J.FOUND_SHORT + [J.TODAY_BAND],
 "qs": [
  {"id": "D1", "t": "Where the fuel line lives",
   "ctx": "What keeps a Stacker running turned out to be fuel, not heat. Fuel back for stacks landed on one mutant is Drip Tray's rule, and today it is one exotic of three.",
   "opts": [
    o("swap", "Swap them: Drip Tray becomes Hellmouth's 2-piece, Banked Fire becomes the exotic", "Nothing is rewritten. The 2-piece does what a Stacker needs first, and the exotic is a choice again (Gusher, Clarified or Banked Fire) instead of the one every Stacker must wear.", True),
    o("lard", "Make fuel back Lard's own rule, in place of the pour", "Every Lard gun gets it. Hellmouth 2 stays Banked Fire. Gusher and Drip Tray are rewritten, and the pour goes."),
    o("asis", "Leave the kit as agreed", "It reaches today's level only with Drip Tray worn."),
   ]},
  {"id": "D2", "t": "What a finished kit should hold",
   "ctx": "The lab needs one target to size all fifteen kits to. Today's builds are spread over nine levels.",
   "opts": [
    o("35", "35: today's upper quarter", "A kit made by the rules sits with today's good builds. Its stated weakness costs it a few levels in the place that punishes it.", True),
    o("33", "33: the middle of today's builds"),
    o("38", "38: level with today's best"),
    o("own", "Each kit against today's builds of its own set", "Sets that were loot sets have nothing to compare with."),
   ]},
  {"id": "D3", "t": "The next kit to build in the lab",
   "ctx": "The Stacker's rules need the swap above and a sizing pass. The Blanket's kit is in sections A to C.",
   "opts": [
    o("both", "Size the Stacker and build the Blanket together, and show me both tables", "", True),
    o("stacker", "Finish the Stacker first; the Blanket waits for its numbers"),
   ]},
  {"id": "D4", "t": "Anything else", "text": True, "ctx": "A line you would word differently, a piece that is missing, a number that looks wrong."},
 ]}
SECTIONS = ABC + [D]
if __name__ == "__main__":
    n = sum(len(s["qs"]) for s in SECTIONS); print(n, "questions")
    for s in SECTIONS:
        for q in s["qs"]:
            recs = [x["label"] for x in q.get("opts", []) if x.get("rec")]
            print(q["id"], "|", q["t"], "|", recs)

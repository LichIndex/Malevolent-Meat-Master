# The seventh archetype survey: what came back from the lab for the five pieces sent there.
import sys
sys.path.insert(0, "/home/claude/arche")
import data7 as K

def o(i, label, desc="", rec=False):
    return {"id": i, "label": label, "desc": desc, "rec": rec}

SECTIONS = [
 {"id": "A", "title": "The Blanket's three", "chip": "Blanket", "label": "What flew",
  "intro": ["Your survey 6 picks are in the lab kits. Eleven candidate rules were flown for the five pieces you sent back. Every option below says what it measured against the kit without it. Nothing is released."],
  "today": [
   "The Blanket with Mist, Head Count and Ferment holds 35.9 at the balanced place, 33.9 at the health place, 28.2 at the armor place.",
   "Flown and worth nothing as Napalm's rule: Clings as agreed, fuel trickling back from every mutant alight, Napalm not running out while eight are alight.",
   "Flown and worth nothing for Glob Launcher: globs that light far knots while the flame stays. The count nearly doubled, but Whole Hog stops paying at twenty.",
   K.NOISE,
  ],
  "qs": [
   {"id": "A1", "t": "Napalm's rule", "ctx": "The rule every Napalm gun gets, and the Blanket is built on.",
    "opts": [
     o("double", "Clings: a mutant already alight takes two stacks from every unit", "Flown: 1 to 3 levels over no rule. Less on a kit already near 36.", True),
     o("asis", "Clings as agreed: a mutant's last stack never runs out", "Flown: nothing."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A2", "t": "Glob Launcher", "ctx": "Today it lands everything the pump would spray as a splat twice a second, three times as hard. Survey 5 took the x3 off.",
    "opts": [
     o("today", "As today, with its x3 back", "Flown: 1 to 3 levels over no exotic. The x3 comes with a real change in how the gun fires, so it is not a bare stat line.", True),
     o("open", "Leave it open", "Without the x3 it flew a level worse than no exotic."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "A3", "t": "Seeps Through", "ctx": "",
    "opts": [
     o("roast", "The fire feeds itself: with eight alight, every mutant alight takes Napalm stacks each second with no fuel spent", "Flown: 1 to 2.5 levels at 160 stacks a second. I size it to about two.", True),
     o("open", "Leave it open"),
     o("note", "Your idea (in the note)"),
    ]},
  ]},
 {"id": "B", "title": "The Stacker's two", "chip": "Stacker", "label": "What flew",
  "intro": ["Nothing flown for Gusher or Banked Fire earns its place. I would sooner bring you that than a filler."],
  "today": [
   "The Stacker with the pour as fuel and Clarified holds 35.8, 35.5 and 29.7.",
   "Flown for Gusher and under the noise: flow on a held trigger, less heat, stacks carried over a kill, splash onto the two or four nearest mutants.",
   "The one that shows: from 1,000 Lard stacks, Lard hits twice as hard. 1.6 levels at the balanced place, under the noise elsewhere, and it is Well Done's job done twice.",
   "An exotic part is weaker than the part it replaces. On the line, the flow part, that costs almost half the gun's flow and 2 to 4 levels. No rule flown there pays that back.",
   "The pilot: breaking off for a mutant about to bite flew 1 to 4 levels worse. With the pour as fuel its own pilot is level with today's, so it stays as you agreed it.",
  ],
  "qs": [
   {"id": "B1", "t": "Gusher", "ctx": "Clarified is worth 1 to 2 levels where there are shells and stays.",
    "opts": [
     o("open", "Leave Gusher open until other kits show what else earns a place", "The Stacker flies with Clarified or with nothing until then.", True),
     o("deep", "Deep Fat: from 1,000 Lard stacks on a mutant, Lard hits twice as hard", "Flown: 1.6 at the balanced place. A fifth step of Well Done."),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B2", "t": "Banked Fire, and the exotic on the line", "ctx": "",
    "opts": [
     o("go", "Banked Fire goes, and the Stacker has no exotic on the line", "Its own exotics are the pump's and the filter's. A third waits for a part it costs less to give up.", True),
     o("keep", "Keep Banked Fire on the line for a build that is short of heat room"),
     o("note", "Your idea (in the note)"),
    ]},
   {"id": "B3", "t": "Anything else", "text": True, "ctx": "An idea for Gusher, a number that looks wrong, something to fly."},
  ]},
]
if __name__ == "__main__":
    print(sum(len(s["qs"]) for s in SECTIONS), "questions")

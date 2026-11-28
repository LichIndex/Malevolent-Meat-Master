# The status sheet survey (after v0.9.97). Mockups are drawn 16:9, as a 1920 x 1080 window.
def o(i, label, desc="", rec=False, mock=""):
    d = {"id": i, "label": label, "desc": desc, "rec": rec}
    if mock:
        d["mock"] = mock
    return d

def b(title, lines="uuu", style=""):
    m = {"u": "<u></u>", "s": "<u class='s'></u>", "t": "<u class='t'></u>", "p": "<u class='p'></u>", "h": "<u class='h'></u>", "g": "<u class='g'></u>"}
    return "<div class='b' style='%s'><i>%s</i>%s</div>" % (style, title, "".join(m[c] for c in lines))

HD = "<div class='hd'>FLAMETHROWER STATUS <span>PEAK DPS 1243 · 4 TANKS · RANGE 677</span></div>"
KP = "<div class='kp'>" + "".join("<div class='b'>%s<small>%s</small></div>" % kv for kv in [("1,243", "PEAK DPS"), ("29", "HOLDS THREAT"), ("12 s", "TO THE HISS"), ("27 s", "A TANK"), ("677", "RANGE")]) + "</div>"

M_COLS = ("<div class='g' style='grid-template-rows:auto 1fr'>" + HD +
  "<div class='g' style='grid-template-columns:1fr 1fr 1.15fr'>"
  "<div class='g' style='grid-template-rows:1fr 2.4fr'>" + b("THE RIG", "", "background:#232a35") + b("7 PARTS", "tusptusptusp") + "</div>"
  "<div class='g' style='grid-template-rows:1.3fr 1.7fr'>" + b("CORE STATS", "hsususg") + b("4 TANKS", "gusugusug") + "</div>"
  "<div class='g' style='grid-template-rows:3fr auto'>" + b("EFFECTS &amp; SETS", "tusputusgggusus") + b("ARMOR", "s") + "</div>"
  "</div></div>")

M_TABS = ("<div class='g' style='grid-template-rows:auto auto auto 1fr'>" + HD + KP +
  "<div class='tabs'><b>THE KIT</b><b>FUEL &amp; HEAT</b><b class='on'>EFFECTS &amp; SETS</b><b>TOTALS</b></div>"
  "<div class='g' style='grid-template-columns:1fr 1fr 1fr'>" + b("MELTDOWN 5/5", "gggsg") + b("7 LANES", "tustustus") + b("7 BEHAVIORS", "pupupupu") +
  "</div></div>")

M_RAIL = ("<div class='g' style='grid-template-rows:auto 1fr'>" + HD +
  "<div class='g' style='grid-template-columns:0.9fr 2.6fr'>"
  "<div class='g' style='grid-template-rows:0.9fr auto 2fr'>" + b("THE RIG", "", "background:#232a35") +
  "<div class='kp' style='flex-wrap:wrap'><div class='b'>1,243<small>DPS</small></div><div class='b'>29<small>HOLDS</small></div><div class='b'>12 s<small>HISS</small></div></div>" +
  b("7 PARTS", "tsptsptsptsp") + "</div>"
  "<div class='g' style='grid-template-columns:1fr 1fr 1fr;grid-template-rows:1fr 1fr 1fr'>" +
  b("MELTDOWN 5/5", "gggg") + b("EXOTIC", "hus") + b("TANK 1 RAD SYRUP", "gus") + b("LANES", "tustus") + b("BEHAVIORS", "pupup") + b("TANK 2 HOOCH", "gus") +
  b("AFFIX TOTALS", "ususu") + b("HEAT &amp; FLOW", "hsus") + b("TANKS 3, 4 · ARMOR", "gusg") +
  "</div></div></div>")

M_DOLL = ("<div class='g' style='grid-template-rows:auto 1fr auto'>" + HD +
  "<div class='g' style='grid-template-columns:1fr 1.5fr 1fr'>"
  "<div class='g' style='grid-template-rows:1fr 1fr 1fr 1fr'>" + b("FUEL LINE", "tp") + b("NOZZLE", "hp") + b("CHASSIS", "tp") + b("PUMP", "hp") + "</div>"
  "<div class='g' style='grid-template-rows:2fr auto'><div class='b rig'><i>THE RIG, LARGE</i></div>" + KP + "</div>"
  "<div class='g' style='grid-template-rows:1fr 1fr 1fr 1fr'>" + b("IGNITER", "tp") + b("FILTER", "tp") + b("SHROUD", "tp") + b("EFFECTS &amp; SETS &gt;", "s", "border-color:#ffb43b") + "</div>"
  "</div>"
  "<div class='g' style='grid-template-columns:1fr 1fr 1fr 1fr'>" + b("TANK 1", "g") + b("TANK 2", "g") + b("TANK 3", "g") + b("TANK 4", "g") + "</div>"
  "</div>")

SECTIONS = [
 {"id": "A", "title": "The layout", "chip": "Layout", "label": "The sheet today",
  "intro": ["The sheet shows four things: the kit (the rig and its seven parts), the numbers (flow, heat, the tanks), what the kit does (lanes, behaviors, the set, the exotic) and the totals (affixes, the Emporium's lines, what is capped). Today they are three columns of small capitals."],
  "today": [
   "On your maximized window (2560 wide) the Emporium's lines sat on one line of CORE STATS, that column took the width of its text, and EFFECTS & SETS was left about 110 pixels: one word a line.",
   "v0.9.97 makes the three columns share the width and wraps long values. That is the first layout below, and it stays whatever you choose here until the new sheet is built.",
   "Your earlier rule for a bigger window: show more, do not scale up.",
  ],
  "qs": [
   {"id": "A1", "t": "Which layout",
    "ctx": "Drawn as a 1920 by 1080 window. Teal lines are parts and lanes, purple behaviors, green set bonuses and tanks, orange heat and the exotic.",
    "opts": [
     o("rail", "A rail and cards", "The kit stays on the left: the rig, three headline numbers, the seven parts. Everything else is cards that fill the rest, three across at 1920 and four at 2560, each with room for readable text. Nothing is behind a click; a small window scrolls the cards.", True, M_RAIL),
     o("tabs", "Tabs", "Headline numbers on top, then THE KIT, FUEL & HEAT, EFFECTS & SETS and TOTALS, each using the whole width. The largest text; you see one topic at a time.", False, M_TABS),
     o("doll", "The rig in the middle", "A large rig with its parts around it and the tanks along the bottom, like a character sheet. Effects and sets open as a second page.", False, M_DOLL),
     o("cols", "Three columns that hold", "Today's sheet with v0.9.97's fix and nothing else.", False, M_COLS),
    ]},
   {"id": "A2", "t": "The headline numbers",
    "ctx": "The header says PEAK DPS, the tank count, RANGE and how many effects are on. The score (holds threat N) is not on the sheet at all.",
    "opts": [
     o("five", "Five big numbers: peak DPS, holds threat N at the place you are going, seconds to the hiss, seconds a tank lasts, range", "The score is what the 8-Ball flies by; it belongs on the sheet.", True),
     o("three", "Three: peak DPS, holds threat N, range"),
     o("leave", "The one line as it is"),
    ]},
  ]},
 {"id": "B", "title": "What is in it", "chip": "Content", "label": "Today",
  "intro": ["Whatever the layout, five things about the words and the cards."],
  "today": [
   "Every word on the sheet is in capitals at the small size (13), and notes under a number are size 10.",
   "A part's affixes run together on wrapped lines: RECYCLING +26% FUEL REGEN · CATALYTIC +19% REACTION POWER · BULGING +41% TANK CAPACITY.",
   "EFFECTS & SETS is one long text: seven lanes, then behaviors, then the set's ladder, then affix totals.",
  ],
  "qs": [
   {"id": "B1", "t": "Capitals",
    "ctx": "Long sentences in capitals are the hardest part of the sheet to read (a lane's or an exotic's rule runs to forty words).",
    "opts": [
     o("mixed", "Names and numbers in capitals, sentences in ordinary case", "MELTDOWN 5/5 stays as it is; \"A mutant that dies with Rad Syrup on it throws 34% of its stacks...\" reads as a sentence.", True),
     o("bigger", "All capitals, one size larger"),
     o("leave", "All capitals as now"),
    ]},
   {"id": "B2", "t": "A part's affixes",
    "ctx": "",
    "opts": [
     o("lines", "One affix a line, with a small bar for how good its roll is", "The build asks for rolls of 75% and better; the bar shows which are there.", True),
     o("lines0", "One affix a line, no bar"),
     o("leave", "Run together as now"),
    ]},
   {"id": "B3", "t": "How the effects are grouped",
    "ctx": "You have said damage lands through channels (stacks, flashpoint, blasts, reactions, the exotic's own).",
    "opts": [
     o("source", "By where they come from: the set, the exotic, lanes, behaviors, affix totals", "One card each. It answers \"what is this part doing for me\".", True),
     o("channel", "By what they feed: each damage channel, then fuel, heat and reach", "It answers \"what is building my stacks\". A rule that feeds two channels appears twice. More work: every effect needs tagging."),
     o("both", "By source, with a small tag on each line for the channel it feeds"),
    ]},
   {"id": "B4", "t": "The Emporium's lines",
    "ctx": "Eleven of them on your truck, on one line today.",
    "opts": [
     o("card", "Their own card, one line each", "", True),
     o("fold", "Folded into the numbers they change (FLOW 62.8, +15% from Berries)", "Nothing separate to read; the note under each number gets longer."),
     o("hide", "A count, with the list on hover"),
    ]},
   {"id": "B5", "t": "The sheet in a run (from the pause menu)",
    "ctx": "",
    "opts": [
     o("same", "The same sheet", "", True),
     o("short", "A shorter one: the numbers and the tanks, with the full sheet a button away"),
    ]},
   {"id": "B6", "t": "Anything else the sheet should show or drop", "text": True, "ctx": "For example: what MY BUILD still asks of each part, the last run's meter, a comparison with a saved loadout."},
  ]},
]

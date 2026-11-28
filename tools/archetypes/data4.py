"""Draft 4: survey 3 decided the shape of a kit. The Stacker's kit is the first one written end to end (words, no numbers)."""
import collections
import data as D, data2 as E, data3 as G

S3 = [
 ("A1", "Lard's rule", "Pours: the longer the trigger is held on Lard, the faster it flows; it falls back when you let go", True),
 ("A2", "Napalm's rule", "Clings: a mutant lit with Napalm stays alight; its last Napalm stack does not run out", True),
 ("A3", "Thermite's rule", "Eats plate: armor Thermite has burned stays soft; every fuel bites it better for the rest of that mutant's life", True),
 ("A4", "Ion Gel's rule", "Holds a charge: an idle Ion Gel tank charges up, and the charge goes out as extra hit over the next seconds of fire", True),
 ("A5", "Hooch's rule", "Goes up: half of every Hooch stack lands at once; the rest burns as usual", True),
 ("A6", "Rad Syrup's rule", "Ages, as today: a stack hits harder the older it is", True),
 ("A7", "Fryer Oil's rule", "Renders: what Fryer Oil kills puts fuel back in the tank", False),
 ("B1", "A set's four lines", "A ladder: 2 keeps it running, 3 is the engine, 4 is the engine's big rule, five is the payoff", True),
 ("B2", "Keystones", "One for each archetype: fifteen", True),
 ("B3", "A fuel's seven exotics", "Three for its own archetype, two and one for the two it leans to, one for the pairs", True),
 ("B4", "Where each fuel leans", "As drawn", True),
 ("B5", "Behaviors", "Two for each archetype: one that needs its engine, one any build can borrow", True),
 ("B6", "Lanes", "Lanes are how the gun handles, and nothing more", True),
 ("C1", "The fifteen homes", "As drawn", True),
 ("C2", "The three hybrids", "All seven bridges picked: Breaker and Spreader, Warden and Slow Burn, Reactor and Stacker, Stacker and Furnace, Brawler and Flash, Frenzy and Detonator, Hunter and Combo", False),
 ("C3", "Pieces that fit no archetype", "Rewrite each for an archetype, keeping the name where it still fits", True),
 ("D1", "How the 42 get written", "A grid with a logic: the fuel burning decides the mark, the fuel landing decides the pop", True),
 ("D2", "When the 42 get written", "After the first kits", True),
 ("D3", "The order of work", "One archetype end to end first, as the pattern", True),
 ("D4", "Which archetype goes first", "Stacker", True),
]
DECIDED3 = [
 "The fuel rules. Lard pours: its flow climbs while the trigger is held. Napalm clings: a mutant lit with it stays alight. Thermite eats plate: armor it has burned stays soft. Ion Gel holds a charge. Hooch goes up: half of every stack lands at once. Rad Syrup ages, as today. Fryer Oil renders: what it kills puts fuel back in the tank.",
 "A set is a ladder: 2 pieces keep it running, 3 is the engine, 4 is the engine's big rule, five is the payoff.",
 "Every archetype gets a keystone: fifteen.",
 "A fuel's seven exotics: three for its own archetype, two and one for the two it leans to, one for the pairs.",
 "The leans: Lard to Warden and Brawler; Napalm to Spreader and Warden; Thermite to Furnace and Hunter; Ion Gel to Breaker and Spreader; Hooch to Detonator and Furnace; Rad Syrup to Hunter and Stacker; Fryer Oil to Brawler and Detonator.",
 "Two behaviors for each archetype: one that needs its engine, one any build can borrow. Thirty.",
 "Lanes are how the gun handles and carry no bonus of their own.",
 "The fifteen set homes stand as drawn.",
 "Pieces that fit no archetype are rewritten for one, keeping the name where it fits.",
 "The 42 pair effects are written on a grid: the fuel burning decides the mark, the fuel landing decides the pop. They come after the first kits.",
 "Kits are written one archetype end to end first, as the pattern. The Stacker goes first.",
 "Open: you picked all seven bridges for hybrids, where three sets are left over. Survey 4 asks.",
]
FUEL_RULE = {"Lard": "Pours: the longer the trigger is held on Lard, the faster it flows; it falls back when you let go.",
             "Napalm": "Clings: a mutant lit with Napalm stays alight; its last Napalm stack does not run out.",
             "Thermite": "Eats plate: armor Thermite has burned stays soft; every fuel bites it better for the rest of that mutant's life.",
             "Ion Gel": "Holds a charge: an Ion Gel tank that is not firing charges up; the charge goes out as extra hit over the next seconds of fire.",
             "Hooch": "Goes up: half of every Hooch stack lands at once; the rest burns as usual.",
             "Rad Syrup": "Ages: a stack hits harder the older it is (as today).",
             "Fryer Oil": "Renders: what Fryer Oil kills puts fuel back in the tank."}
LANE_TO = {"Stoker": "Stacker", "Bloom": "Brawler", "Lance (nozzle)": "Hunter", "Accumulator": "Charger", "Spool-Up Coil": "Lard's rule (Pours) now does this",
           "Vent Cowl": "Furnace", "Smoulder": "Slow Burn", "Fan": "Blanket", "Flash (igniter)": "Flash"}

def ledger():
    out = []
    for p in G.ledger():
        q = dict(p)
        if p["kind"] == "Lane" and p["name"] in LANE_TO:
            to = LANE_TO[p["name"]]
            q["verdict"] = "Stays, trimmed"
            q["why"] = "A lane is handling only (survey 3). Its bonus goes: %s." % (to if to.startswith("Lard") else "to the %s's kit" % to if to not in ("Flash", "Slow Burn") else "to %s's kit" % to)
        elif p["verdict"] == "No archetype":
            q["verdict"] = "Rewrite"; q["why"] = "Fits no archetype: rewritten for one, keeping the name where it fits (survey 3). " + p["why"]
        elif p["kind"] == "Keystone" and p["name"] == "Gatling Drum":
            q["verdict"] = "Open"; q["why"] = "One keystone for each archetype (survey 3), and the Reactor has Reaction Chamber. Gatling Drum needs another home; decided with the two-fuel kits."
        elif p["kind"] == "Affix" and p["verdict"] == "Open":
            q["verdict"] = "Rewrite"; q["why"] = p["why"] + " Affixes are plain stats only; decided with its archetype's kit."
        out.append(q)
    return out

# ------------------------------------------------------------------ the Stacker's kit, draft
# Each choice: (survey question id, [(option id, name, text, recommended)])
CH = {
 "set2": ("A1", [("banked", "Banked Fire", "While you hold the trigger on a mutant that already carries your stacks, the gun makes less heat, and less still the more it carries.", True),
                 ("steady", "Steady Hand", "A burst held without a break costs less fuel the longer it runs.", False),
                 ("both", "A little of each", "Less heat and less fuel, each by half as much.", False)]),
 "set3": ("A2", [("digin", "Dig In", "The longer you stay on one mutant, the more stacks each unit lands on it, up to double. Moving to another mutant starts it again.", True),
                 ("simmer", "Top Up", "Every tenth unit lands a handful of extra stacks on the mutant carrying the most of yours.", False),
                 ("funnel", "Funnel", "A share of the stacks landing on other mutants in the flame lands on your most-stacked one as well.", False)]),
 "set5": ("A3", [("welldone", "Well Done", "Stacks on a mutant come in steps: at every so many, all your stacks on it hit harder. Each step multiplies the last.", True),
                 ("basted", "Basted", "All your stacks on a mutant hit harder for each stack it carries, in a straight line, up to a cap.", False),
                 ("rupture", "Rupture", "At a set count the mutant ruptures once: everything left on it lands at once, and the count starts again.", False)]),
 "key": ("B1", [("pinhole", "Pinhole (nozzle)", "The flame becomes one stream. Each unit lands several stacks on the one mutant you aim at, and nothing on the rest. Cost: the nozzle's slot, and no crowd at all.", True),
                ("distill", "Double Distill, rewritten (filter)", "Every unit lands two stacks where it landed one. Cost, as today: each unit takes 1.25 fuel and makes 15% more heat. A name players know, but it changes the price of firing more than the way.", False),
                ("grip", "Dead Man's Grip (shroud)", "The trigger locks: once you fire you cannot stop until the tank is dry or the gun locks out. While it runs, each unit lands more stacks the longer the burst has lasted.", False)]),
 "lend": ("B3", [("fixated", "Fixated", "The longer you have fired one fuel without changing, the harder its stacks hit. Today's behavior, made its own multiplier so it thins nothing.", True),
                 ("stoker", "Stoked (the Stoker igniter's line)", "Each stack on a mutant past its tenth makes all its stacks hit a little harder. The lane gives this up under your lanes answer.", False)]),
 "pilot": ("C1", [("most", "The mutant already carrying the most of your stacks; if none, the toughest in reach", "It finishes what it started, and starts on bosses and elites.", True),
                  ("tough", "Always the toughest in reach", "Boss, then elites, then the biggest. It will leave a half-cooked mutant for a bigger one.", False),
                  ("near", "The one nearest the truck", "Safest. It changes target most often, which a Stacker likes least.", False)]),
}
def rec(key): return next(o for o in CH[key][1] if o[3])

EXOTICS = [
 ("Gusher", "Lard, pump (Drippings Bellows)", "Lard adds no heat, flows +100% and bites shields and armor at x1.", "Stays, retool",
  "Lard's pour climbs twice as high. (Its flow line was Lard's rule before the rule existed; the no-heat and bite lines go.)", "Engine"),
 ("Clarified", "Lard, filter (Drippings Sieve)", "Lard bites shields at x2 and armor at x1.", "Rewrite",
  "On a mutant carrying enough Lard stacks, Lard bites its shield and armor as well as it bites health. (Still a bite fix, but one the engine has to earn.)", "Payoff"),
 ("Drip Tray, today's Rendering", "Lard, line (Schmaltz Aorta)", "Lard bites armor at x2 and shields at x1. A mutant that dies with Lard on it puts fuel back in the tank.", "Rewrite",
  "Every so many Lard stacks landed on one mutant put fuel back in the tank. (Fuel back for depth, not for kills. It needs a new name: fuel back on a kill is now Fryer Oil's rule, Renders.)", "Keeps it running"),
 ("Dose", "Rad Syrup, pump (Isotope Bellows)", "Every Rad stack that has ever landed on a mutant raises Rad Syrup's damage on it by 10% (up to +400%).", "Stays",
  "As today. Rad Syrup's one Stacker piece: it counts every stack that ever landed, so it keeps paying after stacks run out.", "Payoff"),
]
def kit_rows():
    r = []
    def add(slot, piece, today, draft, job, part, q=""):
        r.append(dict(slot=slot, piece=piece, today=today, draft=draft, job=job, part=part, q=q))
    add("Fuel rule", "Lard: Pours", "Lard has no rule today.", FUEL_RULE["Lard"], "Engine", "Fire leaving the gun: flow", "Decided (survey 3)")
    o = rec("set2"); add("Set, 2 pieces", "Hellmouth 2: " + o[1], "All fuels +220% stack damage. A plain stat line: it goes.", o[2], "Keeps it running", "Heat room to keep firing", "Survey 4, A1")
    o = rec("set3"); add("Set, 3 pieces", "Hellmouth 3: " + o[1], "All fuels +20% burn duration and +30% stack damage. Plain stats: it goes.", o[2], "Engine", "Fire leaving the gun: extra stacks", "Survey 4, A2")
    add("Set, 4 pieces", "Hellmouth 4: Hellmouth", "Stacks stop expiring while the mutant stays in the cone.", "As today. The count on a mutant you stay on only climbs.", "The engine's big rule", "How long it burns", "Stays")
    o = rec("set5"); add("Set, five pieces", "Hellmouth five: " + o[1], "Blowoff: at half heat or more, a volley may hit x2 and stun. A Furnace's payoff: it moves to Boiler Room, which already has it.", o[2], "Payoff", "What the mutant takes: for the stacks on it", "Survey 4, A3 and A4")
    o = rec("key"); add("Keystone", o[1], "The Stacker has no keystone.", o[2], "Changes how you fire", "Fire leaving the gun: extra stacks", "Survey 4, B1")
    for name, where, today, verdict, draft, job in EXOTICS:
        add("Exotic", "%s (%s)" % (name, where), today, draft, job, {"Engine": "Fire leaving the gun: flow", "Payoff": "The bite" if name == "Clarified" else "What the mutant takes: for the stacks on it", "Keeps it running": "Fuel to keep firing"}[job], "Survey 4, B2")
    add("Behavior, its own", "Anvil", "At full Fixated focus every 10th unit lands 12 stacks. Dead without Fixated on another part.", "Every tenth unit lands a dozen stacks on the mutant carrying the most of yours. It no longer needs Fixated.", "Payoff", "Fire leaving the gun: extra stacks", "Survey 4, B4")
    o = rec("lend"); add("Behavior, to lend", o[1], "Each second you fire one fuel, its stacks deal +8% more (up to +160%). It sits in the shared plain sum.", o[2], "Multiplier any build can borrow", "How hard a stack hits: holding one fuel", "Survey 4, B3")
    add("Lanes that suit it", "Gusher line, Booster pump, Saddle Tank, Siphon, Heatsink", "Lanes carry bonuses of their own today.", "Handling only: more flow, one big tank that refills as it fires, fast cooling. The whole Volume family uses these.", "Keeps it running", "Flow, fuel, heat room", "Decided (survey 3)")
    add("Affixes to top up", "Pressurized, Recycling, Bulging, Cooled, Sticky", "On the ads' kits three affixes sat on all seven parts and overshot the caps.", "Only as far as each cap: flow +150%, regen +300%, capacity +300%, burn +200%. Flow first.", "Filler", "Capped sums", "Decided (survey 1)")
    o = rec("pilot"); add("Pilot", "How the Shoggoth flies it", "One pilot for every build: it sweeps toward whatever is most urgent.", "Aim at: " + o[1][0].lower() + o[1][1:] + ". Hold the trigger and do not let go until it dies or the gun is about to lock out. Change target only on a kill.", "The way to play", "", "Survey 4, C1")
    add("Weakness", "Wide, fast crowds", "", "It needs seconds on each mutant. At swarm places it holds a few threat levels lower, never nothing (survey 1).", "", "", "Decided (survey 1)")
    add("What it may borrow", "Other archetypes' lend behaviors", "", "Multipliers from other parts of the sum: for example the Hunter's Marked on elites. Never a second engine.", "", "", "With each later kit")
    return r
CHECK = [
 ("One engine", "Stacks on one mutant. Every engine piece adds stacks to the target: Lard's pour, Dig In, the keystone, Hellmouth 4 keeping them there."),
 ("Every piece has a job", "Two pieces keep it running (the 2-piece, Drip Tray), five grow the engine (Lard's pour, Dig In, Hellmouth 4, the keystone, Gusher), four cash it in (the five-piece, Clarified, Dose, Anvil), one is lent out (Fixated)."),
 ("No job done twice", "No piece adds to a shared sum or sits under a 'strongest wins'. The pour, Dig In and the keystone all raise stacks landed and multiply one another, so the lab has to size the three together. The five-piece is the only 'harder per stack' line a Lard build wears. One exotic is worn at a time."),
 ("Nothing over a cap", "The kit holds no plain stat. Flow, fuel, cooling and burn come from affixes and tuning, up to their caps."),
 ("Nothing against the engine", "Nothing rewards letting go, swapping fuel or changing target."),
 ("One way to play", "Hold the trigger on one mutant and stay on it."),
 ("A stated weakness", "Wide, fast crowds."),
 ("The tick is fixed", "Nothing here touches the tick. Everything that is 'more' is more stacks landed."),
]

if __name__ == "__main__":
    L = ledger(); print(collections.Counter(p["verdict"] for p in L).most_common())
    for r in kit_rows(): print(r["slot"], "|", r["piece"], "|", r["draft"][:90])
    assert sum(1 for x in S3 if not x[3]) == 2

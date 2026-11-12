"""v0.9.39: writes the eight sets outside the styles as content/sets/<id>.tres."""
SETS = [
 dict(id="hot_plate", name="Hot Plate", color=(1.0, 0.45, 0.2), home="smelter_pits",
  b2=("The far end of your flame leaves a burning patch (4 s): 32 stacks a second on mutants in it", {"hp_patch": 8, "hp_radius": 80, "hp_seconds": 4}, None),
  b3=("The patch burns 64 stacks a second and slows mutants on it 30%", {"hp_patch": 16, "hp_slow": 0.3}, None),
  b4=("FIREBREAK: 96 stacks a second, and patches that touch last as long as any one is fed", {"hp_patch": 24, "hp_join": 1}, None),
  pieces=[("line", "Griddle Line", "Runs hot the whole way."), ("nozzle", "Burner Ring", "Leaves a mark where it points."), ("chassis", "Trivet Frame", "Keeps the tanks off the counter."),
          ("pump", "Grease Trap Pump", "Nobody has emptied it."), ("igniter", "Pilot Ring", "Always on. Always."), ("filter", "Splatter Screen", "Catches most of it."), ("shroud", "Backsplash", "Wipe-clean, in theory.")]),
 dict(id="nutcracker", name="Nutcracker", color=(1.0, 0.82, 0.48), home="tank_graveyard",
  b2=("A broken shield drops Chemicals and broken armor drops Scrap; +40% vs shields and armor", {"nc_drop": 1}, ("breaker_pct", 0.4)),
  b3=("A shell that breaks bursts: 60% of it comes off the same shell of mutants within 120 px", {"nc_burst": 0.6, "nc_radius": 120}, None),
  b4=("CRACK: the burst is 120%, and a shell a burst breaks bursts too", {"nc_burst": 1.2, "nc_chain": 1}, None),
  pieces=[("line", "Lever Line", "Mechanical advantage, in a hose."), ("nozzle", "Cracker Jaw", "Finds the seam."), ("chassis", "Hinge Frame", "Squeaks before it bites."),
          ("pump", "Squeeze Pump", "Slow, then all at once."), ("igniter", "Shell Spark", "For what's inside."), ("filter", "Husk Sieve", "Keeps the bits out."), ("shroud", "Shell Guard", "Made of the last one.")]),
 dict(id="freezer", name="Walk-In Freezer", color=(0.62, 0.91, 1.0), home="static_fields",
  b2=("Burning mutants slow by 6% a second, up to 40%", {"fz_chill": 0.06, "fz_cap": 0.4}, None),
  b3=("At full chill a mutant freezes for 2 s, once every 6 s (a boss 1 s)", {"fz_freeze": 2.0, "fz_freeze_cd": 6}, None),
  b4=("SHATTER: a frozen mutant that dies bursts for 25% of its health onto mutants within 100 px; a frozen mutant under 15% health breaks", {"fz_shatter": 0.25, "fz_radius": 100, "fz_kill": 0.15}, None),
  pieces=[("line", "Frost Line", "Sweats in the heat."), ("nozzle", "Cold Snap", "Fire with a chill on it."), ("chassis", "Meat Hook Frame", "Everything hangs off it."),
          ("pump", "Coolant Pump", "Hums like the back room."), ("igniter", "Freezer Burn", "It's a kind of burn."), ("filter", "Ice Tray", "Twist to release."), ("shroud", "Walk-In Door", "Shut it behind you.")]),
 dict(id="potluck", name="Potluck", color=(0.72, 0.94, 0.38), home="bloat_marsh",
  b2=("A burning mutant passes 5 stacks a second to each mutant touching it", {"pk_pass": 5, "pk_touch": 10}, None),
  b3=("10 stacks a second, to mutants within 40 px", {"pk_pass": 10, "pk_touch": 40}, None),
  b4=("PATIENT ZERO: the mutant carrying the most stacks shares half of them each second with everything within 150 px (a shared stack isn't shared again)", {"pk_zero": 0.5, "pk_zero_reach": 150}, None),
  pieces=[("line", "Serving Line", "Everybody gets some."), ("nozzle", "Ladle", "Generous portions."), ("chassis", "Folding Table", "One leg is short."),
          ("pump", "Punch Bowl Pump", "Don't ask what's in it."), ("igniter", "Sterno", "Keeps it warm for hours."), ("filter", "Casserole Lid", "Somebody's grandmother's."), ("shroud", "Tinfoil", "Take some home.")]),
 dict(id="test_kitchen", name="Test Kitchen", color=(0.78, 0.6, 1.0), home="food_court",
  b2=("A fuel reaction lands 5% of everything burning on the mutant at once", {"tk_pop": 0.05}, None),
  b3=("14%; reactions wait half as long, and each pair of fuels has its own wait (never Spatter)", {"tk_pop": 0.14, "tk_pair": 1, "tk_cd": 0.5}, None),
  b4=("CHAIN REACTION: 23%, and a reaction goes off on the 2 nearest burning mutants too (never Spatter)", {"tk_pop": 0.23, "tk_chain": 2, "tk_chain_reach": 150}, None),
  pieces=[("line", "Pipette Line", "Measured to the drop."), ("nozzle", "Bunsen Nozzle", "Adjust the collar."), ("chassis", "Test Rack", "Labelled, mostly."),
          ("pump", "Centrifuge Pump", "Separates opinions."), ("igniter", "Catalyst Spark", "Speeds things along."), ("filter", "Litmus Filter", "Turns a colour. A bad one."), ("shroud", "Fume Hood", "Keep the sash down.")]),
 dict(id="oven_mitts", name="Oven Mitts", color=(1.0, 0.7, 0.28), home="rust_flats",
  b2=("The pig heals 1 HP each time the threat level rises", {"om_heal": 1}, None),
  b3=("COOKED: a mutant carrying 30 or more stacks does no damage when it reaches you", {"om_cooked": 30}, None),
  b4=("SECOND WIND: once a run, a hit that would kill you leaves you at 3 HP with full armor and lights everything near the truck", {"om_wind": 3}, None),
  pieces=[("line", "Quilted Line", "Padded where it counts."), ("nozzle", "Mitt Nozzle", "Hold the hot end."), ("chassis", "Pot Holder", "Holds pots. And tanks."),
          ("pump", "Apron Pump", "Ties at the back."), ("igniter", "Pilot Thumb", "Singed, not burnt."), ("filter", "Trivet Filter", "Takes the heat."), ("shroud", "Oven Door", "Don't open it to check.")]),
 dict(id="whole_hog", name="Whole Hog", color=(1.0, 0.62, 0.72), home="flesh_farms",
  b2=("Every kill drops its materials", {"wh_mats": 1}, None),
  b3=("Elites and bosses drop their hoard twice (not the meat)", {"wh_hoard": 1}, None),
  b4=("NOSE TO TAIL: a run that gets out brings one more crate for every boss killed, at a better quality", {"wh_tail": 1}, None),
  pieces=[("line", "Gut Line", "Nothing wasted."), ("nozzle", "Snout", "Finds the good bits."), ("chassis", "Spit Frame", "Turns slowly."),
          ("pump", "Trotter Pump", "Four on the floor."), ("igniter", "Crackling", "The best part."), ("filter", "Cheesecloth", "Strain twice."), ("shroud", "Butcher's Apron", "Seen things.")]),
 dict(id="last_call", name="Last Call", color=(0.95, 0.85, 0.3), home="drive_in",
  b2=("The horn sounds 15 s before the truck (not 10), and kills in its window pay x4 (not x3)", {"lc_meat": 4, "lc_window": 15}, None),
  b3=("The gun makes no heat while the truck is starting", {"lc_noheat": 1}, None),
  b4=("ENCORE: when the truck arrives the horn sounds once more: another wave, another window, another 30 s", {"lc_encore": 1}, None),
  pieces=[("line", "Tap Line", "One more, then."), ("nozzle", "Last Round", "On the house."), ("chassis", "Bar Stool", "Spins."),
          ("pump", "Keg Pump", "Mostly foam."), ("igniter", "Closing Time", "You don't have to go home."), ("filter", "Coaster", "Soaked through."), ("shroud", "Shutters", "Half down already.")]),
]
ART = {"nozzle": "part_nozzle_fan", "chassis": "part_chassis_twin", "pump": "part_pump_bilge", "igniter": "part_igniter_flare", "filter": "part_filter_charcoal", "shroud": "part_shroud_radiator"}
LANE = {"line": "gusher", "nozzle": "bloom", "chassis": "rack", "pump": "booster", "igniter": "stoker", "filter": "distiller", "shroud": "vent"}
SUFFIX = {"line": "line", "nozzle": "nozzle", "chassis": "chassis", "pump": "pump", "igniter": "igniter", "filter": "filter", "shroud": "shroud"}


def num(v):
    return ("%d" % v) if float(v).is_integer() and not isinstance(v, float) else repr(float(v))


def col(c):
    return "Color(%s, %s, %s, 1)" % tuple(repr(float(x)) for x in c)


def write(s, root):
    out = ['[gd_resource type="Resource" script_class="SetDef" format=3]', '',
           '[ext_resource type="Script" path="res://scripts/content/set_bonus_def.gd" id="1_bonus"]', '',
           '[ext_resource type="Script" path="res://scripts/content/set_piece_def.gd" id="2_piece"]', '',
           '[ext_resource type="Script" path="res://scripts/content/set_def.gd" id="3_set"]', '']
    for n in (2, 3, 4):
        text, mech, stat = s["b%d" % n]
        out += ['[sub_resource type="Resource" id="Bonus_%d"]' % n, 'script = ExtResource("1_bonus")', 'text = "%s"' % text]
        if stat:
            out += ['stat_1 = "%s"' % stat[0], 'amount_1 = %s' % repr(float(stat[1]))]
        for k, v in mech.items():
            out.append("%s = %s" % (k, repr(float(v))))
        out.append('')
    ids = []
    for slot, name, desc in s["pieces"]:
        rid = "Piece_%s" % slot
        ids.append(rid)
        out += ['[sub_resource type="Resource" id="%s"]' % rid, 'script = ExtResource("2_piece")', 'id = "%s_%s"' % (s["id"], SUFFIX[slot]), 'display_name = "%s"' % name]
        if slot != "line":
            out.append('slot = "%s"' % slot)
        out += ['description = "%s"' % desc, 'cost = 1200']
        if slot == "line":
            out += ['flow = 16.0', 'hose_color = %s' % col(s["color"])]
        elif slot == "igniter":
            out.append('burn_pct = 0.2')
        elif slot == "filter":
            out.append('potency_pct = 0.18')
        if slot in ART:
            out.append('art = "%s"' % ART[slot])
        out += ['lane = "%s"' % LANE[slot], '']
    out += ['[resource]', 'script = ExtResource("3_set")', 'id = "%s"' % s["id"], 'display_name = "%s"' % s["name"], 'color = %s' % col(s["color"]),
            'drops_at = "%s"' % s["home"],
            'pieces = Array[ExtResource("2_piece")]([%s])' % ", ".join('SubResource("%s")' % i for i in ids),
            'bonus_2 = SubResource("Bonus_2")', 'bonus_3 = SubResource("Bonus_3")', 'bonus_4 = SubResource("Bonus_4")', '']
    open("%s/content/sets/%s.tres" % (root, s["id"]), "w").write("\n".join(out))


if __name__ == "__main__":
    import sys
    for s in SETS:
        write(s, sys.argv[1])
    print(len(SETS), "sets written")

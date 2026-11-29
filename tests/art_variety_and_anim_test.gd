extends Node
## Verifies enemy & boss art variety (40 unique mutants + 16 unique destination bosses = 56 unique
## sheets, zero shared textures) and multi-frame animation integrity for enemies, bosses, Pigman,
## and the longhaired grey tabby Chef Cat.
##   godot --headless --path . res://tests/art_variety_and_anim_test.tscn

var passed := 0
var failed := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("PASS ", msg)
	else:
		failed += 1
		print("FAIL ", msg)


func _frame_diff_pixels(id: String, f_a: int, f_b: int) -> int:
	var ta := Art.frame_texture(id, f_a)
	var tb := Art.frame_texture(id, f_b)
	if ta == null or tb == null:
		return 0
	var ia := ta.get_image()
	var ib := tb.get_image()
	if ia == null or ib == null or ia.get_size() != ib.get_size():
		return 0
	var ba := ia.get_data()
	var bb := ib.get_data()
	var n := mini(ba.size(), bb.size())
	var diff := 0
	for i in range(0, n, 4):
		if absi(int(ba[i]) - int(bb[i])) > 8 or absi(int(ba[i + 1]) - int(bb[i + 1])) > 8 or absi(int(ba[i + 2]) - int(bb[i + 2])) > 8 or absi(int(ba[i + 3]) - int(bb[i + 3])) > 16:
			diff += 1
	return diff


func _ready() -> void:
	var all_ids: Array[String] = []
	var seen_paths := {}
	var seen_hashes := {}
	var seen_names := {}

	# 1. All 16 destinations have 16 distinct boss_<dest> sheets + head points
	var boss_ids := {}
	for d in WorldDB.DEST_ORDER:
		var bid := BossDB.body_art(d)
		boss_ids[bid] = true
		all_ids.append(bid)
	check(boss_ids.size() == 16 and WorldDB.DEST_ORDER.size() == 16, "all 16 destinations have 16 distinct BossDB.body_art(dest) sheets")

	var boss_heads_ok := true
	for d in WorldDB.DEST_ORDER:
		var bid := BossDB.body_art(d)
		var def: Dictionary = Art.def(bid)
		if not Art.has_sprite(bid) or int(def.get("hframes", 1)) < 7 or Art.point(bid, "head") == Vector2.ZERO:
			boss_heads_ok = false
	check(boss_heads_ok, "every destination boss has a >=7-frame walk sheet and crown head anchor")

	# 2. All 20 (type x theme) slots have 2 distinct looks = 40 unique mutant sheets
	var mutant_ids := {}
	for tid in EnemyDB.TYPES:
		for th in ["balanced", "armor", "shield", "health"]:
			var looks := EnemyDB.looks_of(tid, th)
			if looks.size() == 2:
				for lk in looks:
					var s := String(lk)
					mutant_ids[s] = true
					all_ids.append(s)
					var nm := EnemyDB.creature_name(s, tid)
					if nm != "":
						seen_names[nm] = true
	check(mutant_ids.size() == 40, "all 20 (type x theme) slots provide main + _alt = 40 distinct mutant sheets (got %d)" % mutant_ids.size())
	check(seen_names.size() == 40, "all 40 mutant sheets have 40 distinct creature names (got %d)" % seen_names.size())

	# 3. Zero repeated PNG paths or file SHA-256 hashes across all 56 creatures (40 mutants + 16 bosses)
	var anim_ok := 0
	for cid in all_ids:
		var def: Dictionary = Art.def(cid)
		var p := String(def.get("path", ""))
		if p != "":
			seen_paths[p] = true
			var sha := FileAccess.get_sha256(p)
			if sha != "":
				seen_hashes[sha] = true
		var hf := int(def.get("hframes", 1))
		if hf >= 7 and (_frame_diff_pixels(cid, 0, 2) > 40 or _frame_diff_pixels(cid, 0, 1) > 40):
			anim_ok += 1
	check(all_ids.size() == 56 and seen_paths.size() == 56, "all 56 mutant + boss sheets reference 56 unique sprite paths (got %d)" % seen_paths.size())
	check(seen_hashes.size() == 56, "all 56 mutant + boss PNG files are byte-unique on disk (got %d unique SHA-256s)" % seen_hashes.size())
	check(anim_ok == 56, "all 56 mutant + boss sheets have multi-frame pixel animation (animated=%d/56)" % anim_ok)

	# 4. Pigman 12-frame body animations & GunRig firing transition
	var pdef: Dictionary = Art.def("player_body")
	var panims: Dictionary = pdef.get("anims", {})
	check(int(pdef.get("hframes", 0)) == 12 and panims.has("idle") and panims.has("fire") and panims.has("hurt") and panims.has("dead") and panims.has("stand"),
		"player_body has 12 frames and idle/fire/hurt/dead/stand animations")
	check(_frame_diff_pixels("player_body", 0, 2) > 25 and _frame_diff_pixels("player_body", 0, 4) > 80 and _frame_diff_pixels("player_body", 4, 6) > 30,
		"player_body animates breathing in idle and recoil/snarl in fire")

	var rig := GunRig.new()
	add_child(rig)
	rig.build({}, ["fuel_lard"])
	rig.set_firing(true)
	var fired_ok := rig.body != null and rig.body.animation == "fire" and rig.arm.animation == "fire"
	rig.set_firing(false)
	var idled_ok := rig.body != null and rig.body.animation == "idle" and rig.arm.animation == "idle"
	rig.queue_free()
	check(fired_ok and idled_ok, "GunRig.set_firing(true/false) switches both Pigman body and arm between fire and idle")

	# 5. Longhaired grey tabby Chef Cat 8-frame counter poses
	var cdef: Dictionary = Art.def("truck_cat")
	check(int(cdef.get("hframes", 0)) == 8, "truck_cat has 8 distinct frames")
	var cat_diffs_ok := (
		_frame_diff_pixels("truck_cat", 0, 1) > 15
		and _frame_diff_pixels("truck_cat", 0, 3) > 40
		and _frame_diff_pixels("truck_cat", 3, 4) > 15
		and _frame_diff_pixels("truck_cat", 5, 6) > 15
		and _frame_diff_pixels("truck_cat", 0, 7) > 20
	)
	check(cat_diffs_ok, "truck_cat animates front blink/knead, side watch/meow, counter walk stride, and startled duck")

	# 6. Option A FX, pickups, food_truck, and live Enemy shield bubble + elite/boss aura
	var fx_ids := ["fx_shield", "fx_glow", "fx_elite_mark", "fx_boss_mark", "fx_burn", "fx_scorch", "fx_splat", "fx_pilot", "pickup_meat", "pickup_crate", "food_truck"]
	var fx_ok := true
	for fid in fx_ids:
		if not Art.has_sprite(fid) or Art.frame_texture(fid, 0) == null:
			fx_ok = false
	check(fx_ok, "all 11 Option A combat FX, pickup, and food_truck sprites load cleanly")

	var sh_img := Art.frame_texture("fx_shield", 0).get_image()
	check(sh_img != null and sh_img.get_pixel(60, 60).a < 0.25, "fx_shield has a translucent center so shielded mutants remain crisp inside")
	check(_frame_diff_pixels("fx_burn", 0, 1) > 40 and _frame_diff_pixels("fx_pilot", 0, 1) > 8 and _frame_diff_pixels("pickup_meat", 0, 1) > 80 and _frame_diff_pixels("food_truck", 0, 1) > 40,
		"fx_burn, fx_pilot, pickup_meat cuts, and food_truck drive frames are distinct")

	check(Enemy.SHOW_AURA and Enemy.SHOW_SHIELD_BUBBLE and Enemy.SHOW_BOSS_PIECE, "Enemy.SHOW_AURA, SHOW_SHIELD_BUBBLE, and SHOW_BOSS_PIECE are all enabled")
	RunController.sim = false
	var mob := Enemy.new()
	mob.setup("glowbag", WorldDB.DESTINATIONS["glow_crater"]["growth"], 4.0, 1.0, true, EnemyDB.art_for("glowbag", "shield"))
	add_child(mob)
	mob._update_visuals(0.016)
	var aura_and_bubble_up := mob._aura != null and mob._bubble != null and mob._bubble.visible and mob._mark != null
	mob.pools["shield"] = 0.0
	mob._update_visuals(0.016)
	var bubble_drops := mob._bubble != null and not mob._bubble.visible
	mob.queue_free()
	check(aura_and_bubble_up and bubble_drops, "shielded elite spawns glowing aura + plasma shield bubble, and hides bubble when shield breaks")

	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

extends Node2D
## Art check: draws the assembled pig (body, arm, every part, tanks, hose)
## in several builds, tank counts (1 to 4) and aim angles at 1.5x zoom. Use it after
## changing player or part art, or the attachment points in art_manifest.gd.
## Press F6. With "-- out=/path.png" it saves a screenshot and quits.

const BUILDS := [
	{"parts": ["line_hose", "nozzle_bell", "chassis_strap", "pump_hand", "igniter_spark", "filter_sock", "shroud_tape"], "tanks": ["fuel_lard"], "aim": 0.0},
	{"parts": ["line_gusher_t1", "nozzle_fan_t1", "chassis_carousel_t2", "pump_booster_t1", "igniter_smoulder_t1", "filter_distiller_t1", "shroud_heatsink_t1"], "tanks": ["fuel_lard", "fuel_thermite"], "aim": -15.0},
	{"parts": ["line_gusher_t3", "nozzle_bloom_t2", "chassis_rack_t3", "pump_booster_t3", "igniter_smoulder_t3", "filter_distiller_t3", "shroud_insulated_t3"], "tanks": ["fuel_napalm", "fuel_ion", "fuel_hooch"], "aim": 10.0},
	{"parts": ["line_gusher_t4", "nozzle_lance_t1", "chassis_carousel_t2", "pump_booster_t3", "igniter_smoulder_t3", "filter_distiller_t3", "shroud_insulated_t3"], "tanks": ["fuel_ion", "fuel_napalm"], "aim": -30.0},
	{"parts": ["line_gusher_t2", "nozzle_bloom_t3", "chassis_rack_t4", "pump_booster_t1", "igniter_smoulder_t1", "filter_sock", "shroud_heatsink_t1"], "tanks": ["fuel_hooch", "fuel_lard", "fuel_thermite", "fuel_ion"], "aim": 25.0},
	{"parts": ["glacier_line", "glacier_bell", "foundry_cradle", "tesla_pump", "hellmouth_spark", "grease_trap", "hellmouth_hood"], "tanks": ["fuel_napalm", "fuel_lard"], "aim": 0.0},
]


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("4a3e36"))
	var zoom := 1.5
	for i in BUILDS.size():
		var b: Dictionary = BUILDS[i]
		var holder := Node2D.new()
		holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.scale = Vector2(zoom, zoom)
		holder.position = Vector2(200 + (i % 2) * 640, 225 + (i / 2) * 235)
		add_child(holder)
		var rig := GunRig.new()
		holder.add_child(rig)
		var parts := {}
		for base in b["parts"]:
			parts[ItemDB.part_def(base)["slot"]] = {"base": base}
		var mods := []                        # v0.8.5: a tank mod on every other mount
		for k in b["tanks"].size():
			mods.append(["tankmod_jug", "tankmod_jerrycan_t2", "", "tankmod_jerrycan_t4"][(i + k) % 4])
		rig.build(parts, b["tanks"], mods)
		rig.set_aim(deg_to_rad(b["aim"]))
		var mark := Polygon2D.new()          # muzzle marker
		mark.polygon = PackedVector2Array([Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2), Vector2(-2, 2)])
		mark.color = Color(0, 1, 1)
		mark.position = rig.muzzle_local
		rig.arm_pivot.add_child(mark)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			for k in 6:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(a.substr(4))
			get_tree().quit()

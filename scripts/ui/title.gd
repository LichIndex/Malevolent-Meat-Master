extends Control
## Title screen.

var _confirm_wipe := false
var _wipe_btn: Button
var _title_box: Control
var _flame: CPUParticles2D
var _t := 0.0


func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = Art.texture("bg_wasteland")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.55, 0.45, 0.45)
	add_child(bg)

	# the pig, posing with whatever rig is equipped
	var stage := Node2D.new()
	stage.position = Vector2(300, 640)
	stage.scale = Vector2(2.0, 2.0)
	add_child(stage)
	var rig := GunRig.new()
	stage.add_child(rig)
	var parts := {}
	for slot in ItemDB.SLOTS:
		var it := GameState.find_item(int(GameState.equipped.get(slot, 0)))
		if not it.is_empty():
			parts[slot] = {"base": it["base"]}
	var fuels := []
	for tk in GameState.tanks:
		fuels.append(tk["fuel"])
	rig.build(parts, fuels)
	rig.set_aim(deg_to_rad(-18))
	rig.set_firing(true)
	_flame = CPUParticles2D.new()
	_flame.position = rig.muzzle_local
	_flame.texture = Art.texture("fx_flame")
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flame.material = add
	_flame.amount = 160
	_flame.lifetime = 0.6
	_flame.direction = Vector2.RIGHT
	_flame.spread = 12.0
	_flame.gravity = Vector2(0, -60)
	_flame.initial_velocity_min = 300.0
	_flame.initial_velocity_max = 420.0
	_flame.scale_amount_min = 1.2
	_flame.scale_amount_max = 2.2
	_flame.angle_min = -180.0
	_flame.angle_max = 180.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.98, 0.85, 1.0))
	g.set_color(1, Color(0.35, 0.08, 0.04, 0.0))
	g.add_point(0.15, Color(1.0, 0.82, 0.3, 1.0))
	g.add_point(0.45, Color(1.0, 0.5, 0.1, 0.9))
	_flame.color_ramp = g
	rig.arm_pivot.add_child(_flame)

	# title
	_title_box = VBoxContainer.new()
	_title_box.position = Vector2(560, 90)
	_title_box.custom_minimum_size = Vector2(680, 0)
	add_child(_title_box)
	var t1 := UITheme.label("MALEVOLENT", 80, UITheme.HOT)
	var t2 := UITheme.label("MEAT MASTER", 80, UITheme.ACCENT)
	for l in [t1, t2]:
		l.add_theme_constant_override("outline_size", 18)
		l.add_theme_constant_override("shadow_offset_x", 6)
		l.add_theme_constant_override("shadow_offset_y", 6)
		_title_box.add_child(l)
	var sub := UITheme.label("ROAST THE HORDE  ·  SAUCE THE MEAT  ·  HIGH-FIVE THE CATS",
		UITheme.SIZE_NORMAL, UITheme.TEXT)
	_title_box.add_child(sub)

	# menu
	var menu := VBoxContainer.new()
	menu.position = Vector2(700, 380)
	menu.custom_minimum_size = Vector2(420, 0)
	menu.add_theme_constant_override("separation", 12)
	add_child(menu)
	var has_progress: bool = int(GameState.stats["runs"]) > 0 or GameState.cash > 0
	var go := UITheme.button("CONTINUE" if has_progress else "ENTER THE SMOKEHOUSE", "icon_flame")
	go.custom_minimum_size = Vector2(0, 60)
	go.add_theme_font_size_override("font_size", UITheme.SIZE_BIG)
	go.pressed.connect(_on_start)
	menu.add_child(go)
	_wipe_btn = UITheme.button("WIPE SAVE & START OVER")
	_wipe_btn.custom_minimum_size = Vector2(0, 46)
	_wipe_btn.pressed.connect(_on_wipe)
	_wipe_btn.visible = has_progress
	menu.add_child(_wipe_btn)
	if OS.get_name() != "Web":
		var quit := UITheme.button("QUIT")
		quit.custom_minimum_size = Vector2(0, 46)
		quit.pressed.connect(func(): get_tree().quit())
		menu.add_child(quit)

	var stats := UITheme.label("RUNS %d  ·  EXTRACTIONS %d  ·  BEST THREAT %d  ·  CASH %s" % [
		int(GameState.stats["runs"]), int(GameState.stats["extractions"]),
		int(GameState.stats["best_threat"]), UITheme.money(GameState.cash)], UITheme.SIZE_SMALL, UITheme.TEXT_DIM)
	stats.position = Vector2(560, 600)
	stats.visible = has_progress
	add_child(stats)

	var foot := UITheme.label("v0.2 LATERAL PROGRESSION BUILD  ·  PLACEHOLDER ART  ·  SEPARATE SAVE FROM v0.1", UITheme.SIZE_SMALL, Color("6a5f55"))
	foot.position = Vector2(16, 690)
	add_child(foot)


func _process(delta: float) -> void:
	_t += delta
	_flame.emitting = fmod(_t, 2.4) < 1.5
	_title_box.position.y = 90 + round(sin(_t * 1.6) * 2.0) * 3.0


func _on_start() -> void:
	Sfx.play("ui_click", 0.0, 0.0)
	get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _on_wipe() -> void:
	if not _confirm_wipe:
		_confirm_wipe = true
		_wipe_btn.text = "REALLY? CLICK AGAIN TO WIPE"
		return
	GameState.new_game()
	Sfx.play("death", -6.0, 0.0)
	get_tree().reload_current_scene()

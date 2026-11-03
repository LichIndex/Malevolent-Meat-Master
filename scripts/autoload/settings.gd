extends Node
## Player settings (volume, window mode, screen shake, damage numbers, fire effects).
## Stored apart from the game save in user://settings.cfg, so wiping the save
## or starting a new game keeps them.

signal changed

const PATH := "user://settings.cfg"

var volume := 0.8                    # master volume, 0..1
var fullscreen := false
var screen_shake := true
var damage_numbers := true
## Fire effects: 0 = CLASSIC (the old particle flame), 1 = LIVE LOW, 2 = LIVE HIGH (v0.5 live fire).
var fire_quality := 2


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		volume = clampf(float(cf.get_value("audio", "volume", volume)), 0.0, 1.0)
		fullscreen = bool(cf.get_value("video", "fullscreen", fullscreen))
		screen_shake = bool(cf.get_value("game", "screen_shake", screen_shake))
		damage_numbers = bool(cf.get_value("game", "damage_numbers", damage_numbers))
		fire_quality = clampi(int(cf.get_value("video", "fire_quality", fire_quality)), 0, 2)
	apply()


func set_value(key: String, value) -> void:
	set(key, value)
	apply()
	save()
	changed.emit()


func apply() -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(bus, volume <= 0.001)
	if DisplayServer.get_name() == "headless" or OS.get_name() == "Web":
		return
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if is_full != fullscreen:
		DisplayServer.window_set_mode(want)


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "volume", volume)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("game", "screen_shake", screen_shake)
	cf.set_value("game", "damage_numbers", damage_numbers)
	cf.set_value("video", "fire_quality", fire_quality)
	cf.save(PATH)

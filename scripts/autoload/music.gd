extends Node
## v0.9.18: the ambient score. Two long loops, synthesized (tools/audio/make_audio.py): "wastes" in
## the Smokehouse and the menu, "burn" in a run. They cross-fade over a few seconds when the scene
## changes. SETTINGS has a MUSIC slider (Settings.music, 0 = off). Missing files are silently skipped.

const TRACKS := {"wastes": "res://assets/audio/music/wastes.ogg", "burn": "res://assets/audio/music/burn.ogg"}
const FADE := 4.0                    # s, the cross-fade
const BASE_DB := -9.0                # the score sits under the effects

var current := ""                    # the track playing (or fading in)
var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _fade := 0.0                     # 0..1 toward _b when > 0 (two players: the old one fades out as the new fades in)
var _target_b := false               # which player the current track is on
var _streams := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_a = AudioStreamPlayer.new()
	_b = AudioStreamPlayer.new()
	for p in [_a, _b]:
		p.bus = "Master"
		p.volume_db = -80.0
		add_child(p)
	Settings.changed.connect(_apply_volume)
	get_tree().node_added.connect(_on_node_added)
	_pick_for_scene.call_deferred()


func _stream(id: String) -> AudioStream:
	if _streams.has(id):
		return _streams[id]
	var path := String(TRACKS.get(id, ""))
	var s: AudioStream = null
	if path != "" and ResourceLoader.exists(path):
		s = load(path)
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
	_streams[id] = s
	return s


## The track for a scene: a run plays "burn", everything else "wastes".
func _on_node_added(n: Node) -> void:
	if n.get_parent() == get_tree().root and n != self:
		_pick_for_scene.call_deferred()


func _pick_for_scene() -> void:
	if get_tree() == null:
		return
	var cs := get_tree().current_scene
	var id := "wastes"
	if cs != null and (cs.name == "Run" or cs.has_method("start_extraction")):
		id = "burn"
	play(id)


## Cross-fade to a track ("" = silence).
func play(id: String) -> void:
	if id == current:
		return
	current = id
	if DisplayServer.get_name() == "headless":   # (tests and the release's boot check: no mixer runs, so a
		return                                   #  started stream would count as still in use at exit)
	var into := _a if _target_b else _b          # the free player
	_target_b = not _target_b
	var s := _stream(id) if id != "" else null
	into.stream = s
	if s != null:
		into.play(randf() * 30.0)                # (somewhere into the loop, so it doesn't always start the same)
	_fade = 0.0


func _process(delta: float) -> void:
	if _fade < 1.0:
		_fade = minf(1.0, _fade + delta / FADE)
	_apply_volume()
	if _fade >= 1.0:
		var out := _a if _target_b else _b
		if out.playing:
			out.stop()


func _apply_volume() -> void:
	var v: float = clampf(Settings.music, 0.0, 1.0)
	var lin_in := v * _fade
	var lin_out := v * (1.0 - _fade)
	var pin := _b if _target_b else _a
	var pout := _a if _target_b else _b
	pin.volume_db = BASE_DB + linear_to_db(maxf(lin_in, 0.0001)) if lin_in > 0.001 else -80.0
	pout.volume_db = BASE_DB + linear_to_db(maxf(lin_out, 0.0001)) if lin_out > 0.001 else -80.0
	if v <= 0.001:
		for p in [_a, _b]:
			if p.playing:
				p.stream_paused = true
	else:
		for p in [_a, _b]:
			if p.stream_paused:
				p.stream_paused = false


## Stopped and let go on the way out, so the streams aren't "still in use at exit" (the release's boot check).
func _exit_tree() -> void:
	for p in [_a, _b]:
		if p != null:
			p.stop()
			p.stream = null
	_streams.clear()

extends Node
## Tiny sound manager. Sound IDs map to files in data/art_manifest.gd (SOUNDS),
## so audio is swappable the same way as art. Missing files are silently skipped.

const POOL_SIZE := 14

var master_volume_db := -4.0
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _flame: AudioStreamPlayer
var _last_played := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_flame = AudioStreamPlayer.new()
	add_child(_flame)
	var loop := _stream("flame_loop")
	if loop is AudioStreamWAV:
		var w := loop as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	_flame.stream = loop
	_flame.volume_db = master_volume_db - 6.0


func _stream(id: String) -> AudioStream:
	if _streams.has(id):
		return _streams[id]
	var path := Art.sound_path(id)
	var s: AudioStream = null
	if path != "" and ResourceLoader.exists(path):
		s = load(path)
	_streams[id] = s
	return s


## min_gap stops the same sound machine-gunning when many enemies die at once.
func play(id: String, volume_db := 0.0, pitch_jitter := 0.08, min_gap := 0.03) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(id, -10.0)) < min_gap:
		return
	_last_played[id] = now
	var s := _stream(id)
	if s == null:
		return
	var p := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = s
	p.volume_db = master_volume_db + volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func set_flame(on: bool) -> void:
	if _flame.stream == null:
		return
	if on and not _flame.playing:
		_flame.play()
	elif not on and _flame.playing:
		_flame.stop()

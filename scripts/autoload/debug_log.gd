extends Node
## v0.7.1: the debug log. Every play session writes one plain-text file to a "logs" folder
## next to the game (beside the .exe in a Windows build; the project folder when run from
## Godot), or to the save folder's logs/ if that isn't writable. It records the machine and
## settings, loading and importing saves, time away, every hub action (crafting, refining,
## equipping, stills, kitchen, the crew), each run in detail (the loadout, a snapshot every
## few seconds, hits, overheats, drops, how it ended and what was banked) and every engine or
## script error with its backtrace. Lines are flushed as they're written, so a crash keeps
## everything up to it.
##
## The result screen's COPY RUN LOG puts the last run's part on the clipboard; Settings has
## the on/off switch and OPEN LOG FOLDER. Off in headless runs (tests, the balance lab)
## unless started with begin() or the --debuglog command-line flag.

signal toggled

const KEEP := 30                         # session files kept (oldest deleted)
static var max_bytes := 32 * 1024 * 1024 # a session stops writing past this (a runaway loop)
const ECON_EVERY := 300.0                # seconds between hub economy lines
const PREFIX := "mmm_"

var enabled := false
var dir := ""                            # absolute folder the logs go to
var path := ""                           # this session's file (absolute)
var fallback := false                    # true if the game folder wasn't writable
var errors := 0
var warnings := 0
var run_log: Node = null                 # the RunLog of the run in progress (scripts/run/run_log.gd)

var _f: FileAccess
var _mutex := Mutex.new()
var _bytes := 0
var _capped := false
var _run_lines := PackedStringArray()
var _capturing := false
var _last_run_text := ""
var _catcher: _Catcher
var _econ_t := 0.0
var _econ_prev := {}
var _start_ms := 0
var _last_size := Vector2i.ZERO
var _in_write := false
var _dir_pref := ""                      # a folder begin() was given (kept for turning it back on)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_start_ms = Time.get_ticks_msec()
	var forced := OS.get_cmdline_user_args().has("--debuglog") or OS.get_cmdline_args().has("--debuglog")
	if DisplayServer.get_name() == "headless" and not forced:
		return
	Settings.changed.connect(_on_settings)
	if Settings.debug_log or forced:
		begin()


func _exit_tree() -> void:
	if enabled:
		end("the game closed")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and enabled:
		event("SESSION", "the window is closing")


## Starts a session file in `in_dir` (default: next to the game). Safe to call again.
func begin(in_dir := "") -> bool:
	if enabled:
		return true
	if in_dir != "":
		_dir_pref = in_dir
	var d := _dir_pref if _dir_pref != "" else _game_dir()
	fallback = false
	if not _open_in(d):
		var fb := ProjectSettings.globalize_path("user://logs")
		if _dir_pref != "" or not _open_in(fb):
			return false
		fallback = true
	enabled = true
	errors = 0
	warnings = 0
	_bytes = 0
	_capped = false
	_prune()
	_header()
	if _catcher == null:
		_catcher = _Catcher.new()
		_catcher.sink = self
		OS.add_logger(_catcher)
	if not get_tree().root.size_changed.is_connected(_on_resize):
		get_tree().root.size_changed.connect(_on_resize)
	toggled.emit()
	return true


## Closes the session file (the game keeps running without a log).
func end(why := "") -> void:
	if not enabled:
		return
	var up := (Time.get_ticks_msec() - _start_ms) / 1000.0
	event("SESSION", "end (%s) after %s: %d errors, %d warnings" % [why if why != "" else "log turned off", dur(up), errors, warnings])
	_mutex.lock()
	enabled = false
	if _f:
		_f.close()
		_f = null
	_mutex.unlock()
	if _catcher:
		OS.remove_logger(_catcher)
		_catcher = null
	toggled.emit()


## The folder next to the game: beside the .exe in an exported build, the project folder
## when run from Godot.
func _game_dir() -> String:
	if OS.has_feature("template"):
		return OS.get_executable_path().get_base_dir().path_join("logs")
	return ProjectSettings.globalize_path("res://").path_join("logs")


func _open_in(d: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(d) != OK and not DirAccess.dir_exists_absolute(d):
		return false
	var when := Time.get_datetime_string_from_system(false, true).replace(":", "-").replace(" ", "_")
	var p := d.path_join("%s%s_%s.log" % [PREFIX, when, _version()])
	var n := 2
	while FileAccess.file_exists(p):
		p = d.path_join("%s%s_%s_%d.log" % [PREFIX, when, _version(), n])
		n += 1
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return false
	_f = f
	dir = d
	path = p
	# keep the editor from scanning (or exporting) a logs folder inside the project
	if not OS.has_feature("template") and d.begins_with(ProjectSettings.globalize_path("res://")) and not FileAccess.file_exists(d.path_join(".gdignore")):
		var g := FileAccess.open(d.path_join(".gdignore"), FileAccess.WRITE)
		if g:
			g.close()
	return true


func _prune() -> void:
	var files := []
	for fn in DirAccess.get_files_at(dir):
		if fn.begins_with(PREFIX) and fn.ends_with(".log"):
			files.append(fn)
	files.sort()
	while files.size() > KEEP:
		var old: String = files.pop_front()
		if dir.path_join(old) != path:
			DirAccess.remove_absolute(dir.path_join(old))


# ======================================================================= writing
## One line: "[14:03:22.512] CAT      message". Thread-safe; flushed at once.
func event(cat: String, msg: String) -> void:
	if not enabled:
		return
	_write("[%s] %-8s %s" % [stamp(), cat, msg])


## Local wall-clock time to the millisecond: "14:03:22.512".
func stamp() -> String:
	var u := Time.get_unix_time_from_system()
	var local := int(floor(u)) + int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var t := Time.get_datetime_dict_from_unix_time(local)
	return "%02d:%02d:%02d.%03d" % [t["hour"], t["minute"], t["second"], int(fmod(u, 1.0) * 1000.0)]


## A line with no time stamp (indented details under an event).
func detail(msg: String) -> void:
	if enabled:
		_write("               " + msg)


func _write(line: String) -> void:
	_mutex.lock()
	if _in_write:                        # an error raised while writing: don't loop
		_mutex.unlock()
		return
	_in_write = true
	if _f and not _capped:
		_f.store_line(line)
		_f.flush()
		_bytes += line.length() + 1
		if _bytes > max_bytes:
			_capped = true
			_f.store_line("[log] this session's log is over %.1f MB: stopped writing" % (max_bytes / 1048576.0))
			_f.flush()
	if _capturing:
		_run_lines.append(line)
	_in_write = false
	_mutex.unlock()


## Notify toasts from the game (connected by GameState).
func note(text: String, _color = null) -> void:
	event("NOTE", text)


# ======================================================================= the run section
## The RunLog calls these around a run so COPY RUN LOG can hand over just that part.
func run_begin() -> void:
	_mutex.lock()
	_run_lines = PackedStringArray()
	_capturing = true
	_mutex.unlock()


func run_end() -> void:
	_mutex.lock()
	_capturing = false
	_last_run_text = "\n".join(_run_lines)
	_mutex.unlock()


## The last run's lines (or the run in progress), with a short header, for the clipboard.
func run_text() -> String:
	_mutex.lock()
	var body := "\n".join(_run_lines) if _capturing else _last_run_text
	_mutex.unlock()
	if body == "":
		return ""
	return "Malevolent Meat Master %s debug log (%s)\n%s" % [_version(), path.get_file(), body]


func copy_run() -> bool:
	var t := run_text()
	if t == "":
		return false
	DisplayServer.clipboard_set(t)
	return true


## Writes a whole file into the log folder (or out_dir); returns its path ("" on failure).
func write_file(file_name: String, text: String, out_dir: String = "") -> String:
	var dirs := [out_dir] if out_dir != "" else [dir if dir != "" else _game_dir(), ProjectSettings.globalize_path("user://logs")]
	for d in dirs:
		if DirAccess.make_dir_recursive_absolute(d) != OK and not DirAccess.dir_exists_absolute(d):
			continue
		var f := FileAccess.open(String(d).path_join(file_name), FileAccess.WRITE)
		if f == null:
			continue
		f.store_string(text)
		f.close()
		return String(d).path_join(file_name)
	return ""


## v0.7.2: whether this is a debug build (the Windows download is one, for full error logging).
func debug_build() -> bool:
	return OS.is_debug_build()


func open_folder() -> void:
	var d := dir if dir != "" else _game_dir()
	DirAccess.make_dir_recursive_absolute(d)
	OS.shell_open(d)


# ======================================================================= what's written
func _header() -> void:
	var dt := Time.get_datetime_string_from_system(false, true)
	_write("=== Malevolent Meat Master %s · debug log · %s ===" % [_version(), dt])
	event("SESSION", "start: log %s%s" % [path, " (the game folder wasn't writable, so the save folder)" if fallback else ""])
	detail("build: %s, Godot %s, %s%s" % [_version(), Engine.get_version_info()["string"], "exported" if OS.has_feature("template") else "run from Godot (%s)" % ProjectSettings.globalize_path("res://"),
		" (debug build: every script error is logged)" if OS.is_debug_build() else " (release build: plain script errors aren't reported)"])
	detail("system: %s %s, %s (%d threads), %d MB RAM, locale %s" % [OS.get_name(), OS.get_version(), OS.get_processor_name(),
		OS.get_processor_count(), int(OS.get_memory_info().get("physical", 0)) / 1048576, OS.get_locale()])
	if DisplayServer.get_name() != "headless":
		detail("graphics: %s / %s, %s %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(),
			RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_api_version()])
		var sc := DisplayServer.window_get_current_screen()
		var hz := DisplayServer.screen_get_refresh_rate(sc)
		detail("screen: %s at %s, scale %.2f; window %s (%s)" % [str(DisplayServer.screen_get_size(sc)), ("%.0f Hz" % hz) if hz > 1.0 and not is_nan(hz) else "? Hz",
			DisplayServer.screen_get_scale(sc), str(get_tree().root.size), _win_mode()])
		_last_size = get_tree().root.size
	detail("settings: " + _settings_text())
	detail("balance: " + Tuning.text())                        # v0.7.7: the BALANCE menu
	detail("save: %s" % ProjectSettings.globalize_path("user://"))


func _settings_text() -> String:
	var fq: Array = ["CLASSIC", "LIVE LOW", "LIVE HIGH", "LIVE ULTRA"]
	# v0.7.6: VSync (as set, and as the window really has it if a driver overrides it) and the frame limit
	var vs := "on" if Settings.vsync else "off"
	var real := Settings.vsync_actual()
	if real != "n/a" and real != vs:
		vs += " (window: %s)" % real
	return "volume %d%%, %s, window %dx%d, fire %s, shake %s, numbers %s, fps %s, vsync %s, frame limit %s" % [int(Settings.volume * 100), "fullscreen" if Settings.fullscreen else "windowed",
		Settings.window_w, Settings.window_h, fq[clampi(Settings.fire_quality, 0, 3)], "on" if Settings.screen_shake else "off",
		"on" if Settings.damage_numbers else "off", "on" if Settings.show_fps else "off", vs,
		("%d" % Settings.max_fps) if Settings.max_fps > 0 else "none"]


func _version() -> String:
	var n := String(ProjectSettings.get_setting("application/config/name", ""))
	return "v" + n.get_slice(" v", 1) if n.contains(" v") else "dev"


func _win_mode() -> String:
	match get_tree().root.mode:
		Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN:
			return "fullscreen"
		Window.MODE_MAXIMIZED:
			return "maximized"
	return "windowed"


func _on_settings() -> void:
	if not Settings.debug_log:
		end("turned off in Settings")
		return
	if not enabled:
		begin()
		return
	event("SETTINGS", _settings_text())


func _on_resize() -> void:
	var s := get_tree().root.size
	if s != _last_size:
		_last_size = s
		event("WINDOW", "%s (%s)" % [str(s), _win_mode()])


## An economy line in the hub every few minutes: money, meat at each stage, materials, crew.
func _process(delta: float) -> void:
	if not enabled or GameState.in_run:
		return
	_econ_t += delta
	if _econ_t >= ECON_EVERY:
		_econ_t = 0.0
		econ()


func econ(tag := "ECON") -> void:
	if not enabled:
		return
	var G := GameState
	var sold := int(G.stats.get("sales_cash", 0))
	var since := sold - int(_econ_prev.get("sold", sold))
	_econ_prev["sold"] = sold
	var mats := []
	for m in WorldDB.MAT_ORDER:
		mats.append("%s %d" % [m, int(G.mats.get(m, 0))])
	var crew := []
	for e in G.crew:
		crew.append("%s %s" % [e["name"], G.crew_status(e)])
	var fps := ", fps %d" % Engine.get_frames_per_second() if Engine.get_frames_drawn() > 120 else ""
	# (v0.9.84: Shards and Mutagen went away in v0.9.26 and were still printed here, always 0)
	event(tag, "Sprinkles %s (sales %s since last), meat raw %d / sauced %d / smoker %d / counter %d, %s, stash %d, crew [%s]%s" % [
		UITheme.grouped(int(G.cash)), ("+" if since >= 0 else "") + UITheme.grouped(since), G.raw_count(), G.sauced_count(), G.smoker_count(), G.cooked_count(),
		", ".join(PackedStringArray(mats)), G.stash.size(), ", ".join(PackedStringArray(crew)), fps])


## "Tuned Lance Nozzle T3 q2 lance [burn +12%, range +8%] *toxic #482"
func item(it: Dictionary) -> String:
	if it.is_empty():
		return "(none)"
	var G := GameState
	var bits := [G.item_name(it), "T%d" % G.item_tier(it), "q%d" % int(it.get("quality", 0))]
	var lane := G.item_lane(it)
	if lane != "":
		bits.append(lane)
	if G.item_set(it) != "":
		bits.append("set:" + G.item_set(it))
	var aff := []
	for a in it.get("affixes", []):
		aff.append(G.affix_text(a))
	if not aff.is_empty():
		bits.append("[" + ", ".join(PackedStringArray(aff)) + "]")
	if String(it.get("behavior", "")) != "":
		bits.append("*" + String(it["behavior"]))
	if bool(it.get("locked", false)):
		bits.append("locked")
	bits.append("#%d" % int(it.get("uid", 0)))
	return " ".join(PackedStringArray(bits))


static func dur(sec: float) -> String:
	var s := int(round(maxf(0.0, sec)))
	if s >= 3600:
		return "%dh%02dm" % [s / 3600, (s % 3600) / 60]
	if s >= 60:
		return "%dm%02ds" % [s / 60, s % 60]
	return "%ds" % s


# ======================================================================= engine errors
func _engine(kind: String, text: String, frames: PackedStringArray) -> void:
	if kind == "WARNING":
		warnings += 1
	else:
		errors += 1
	event(kind, text)
	for fr in frames:
		detail("  at " + fr)


## Hears every error and warning Godot reports (script errors with their backtraces, failed
## resource loads, shader errors) and writes them to the log. Called from any thread.
class _Catcher extends Logger:
	var sink: Node
	var _busy := false

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool,
			error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		if _busy or sink == null:
			return
		_busy = true
		var kinds := ["ERROR", "WARNING", "SCRIPT", "SHADER"]
		var kind: String = kinds[clampi(error_type, 0, 3)]
		var msg := rationale if rationale != "" else code
		var where := "%s:%d in %s()" % [file, line, function] if file != "" else function
		var frames := PackedStringArray()
		for bt in script_backtraces:
			if bt == null or bt.is_empty():
				continue
			for i in mini(bt.get_frame_count(), 12):
				frames.append("%s:%d %s()" % [bt.get_frame_file(i), bt.get_frame_line(i), bt.get_frame_function(i)])
		sink._engine(kind, "%s  (%s)%s" % [msg, where, ("  [" + code + "]") if rationale != "" and code != "" and code != rationale else ""], frames)
		_busy = false

	func _log_message(message: String, error: bool) -> void:
		if not error or _busy or sink == null:
			return
		_busy = true
		sink.event("STDERR", message.strip_edges())
		_busy = false

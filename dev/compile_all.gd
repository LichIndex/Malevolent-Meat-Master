extends Node
## v0.9.89: loads every script of the game, the dev tools and the tests, so a dangling reference shows as a
## SCRIPT ERROR without running anything.   godot --headless --path . res://dev/compile_all.tscn
## Prints "COMPILE n scripts, m failed" and each one that failed.


func _ready() -> void:
	var bad := []
	var n := 0
	for root in ["res://scripts", "res://dev", "res://tests"]:
		for path in _walk(root):
			n += 1
			var s = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
			if s == null or not (s is GDScript) or not (s as GDScript).can_instantiate():
				bad.append(path)
	print("COMPILE %d scripts, %d failed" % [n, bad.size()])
	for b in bad:
		print("BAD ", b)
	get_tree().quit(1 if not bad.is_empty() else 0)


func _walk(dir: String) -> Array:
	var out := []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub in d.get_directories():
		out.append_array(_walk(dir.path_join(sub)))
	return out

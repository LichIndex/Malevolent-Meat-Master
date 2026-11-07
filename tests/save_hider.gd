extends RefCounted
## v0.6.2 test helper: sets aside the real saves of other builds (by OLD_SAVES label)
## so an import test only sees the save it wrote, then puts them back.

const SUFFIX := ".hidden_by_test"


static func hide(labels: Array) -> Array:
	var moved := []
	for e in GameState.OLD_SAVES:
		if str(e[0]) in labels:
			# v0.7.11: a build with save slots has a file per slot
			for n in range(1, (int(e[4]) if e.size() > 4 else 1) + 1):
				var p: String = GameState._old_save_path(e, n)
				if FileAccess.file_exists(p):
					DirAccess.rename_absolute(p, p + SUFFIX)
					moved.append(p)
	return moved


static func restore(moved: Array) -> void:
	for p in moved:
		if FileAccess.file_exists(p + SUFFIX):
			if FileAccess.file_exists(p):
				DirAccess.remove_absolute(p)
			DirAccess.rename_absolute(p + SUFFIX, p)

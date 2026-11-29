extends Node
## Art registry. Everything visual is requested by ID from data/art_manifest.gd,
## so placeholder graphics can be replaced without touching gameplay code.

const Manifest := preload("res://data/art_manifest.gd")
const RigArt := preload("res://data/rig_art.gd")        # v0.8.5: the rig's generated parts ("rig_" ids)
const RigStyleArt := preload("res://data/rig_style_art.gd")   # v0.9.4: the rig's fuel styles ("rig_style_" ids)

var _textures := {}
var _frames := {}
var _atlas := {}
var _font: Font


func def(id: String) -> Dictionary:
	if Manifest.SPRITES.has(id):
		return Manifest.SPRITES[id]
	if RigArt.SPRITES.has(id):
		return RigArt.SPRITES[id]
	if RigStyleArt.SPRITES.has(id):
		return RigStyleArt.SPRITES[id]
	push_warning("Art: unknown sprite id '%s'" % id)
	return {}


## v0.9.40: is this id in a manifest? (def() warns about an unknown one; this only asks.)
func has_sprite(id: String) -> bool:
	return id != "" and (Manifest.SPRITES.has(id) or RigArt.SPRITES.has(id) or RigStyleArt.SPRITES.has(id))


func texture(id: String) -> Texture2D:
	if _textures.has(id):
		return _textures[id]
	var d := def(id)
	var tex: Texture2D = null
	var path: String = d.get("path", "")
	if path != "" and ResourceLoader.exists(path):
		tex = load(path)
	if tex == null:
		push_warning("Art: missing texture for '%s' (%s) - using placeholder" % [id, path])
		tex = _missing_texture(d)
	_textures[id] = tex
	return tex


func hframes(id: String) -> int:
	return int(def(id).get("hframes", 1))


func vframes(id: String) -> int:
	return int(def(id).get("vframes", 1))


func frame_size(id: String) -> Vector2:
	var t := texture(id)
	return Vector2(t.get_width() / float(hframes(id)), t.get_height() / float(vframes(id)))


func frame_count(id: String) -> int:
	return hframes(id) * vframes(id)


func scale_of(id: String) -> float:
	return float(def(id).get("scale", 1.0))


func origin_of(id: String) -> Vector2:
	return def(id).get("origin", frame_size(id) * 0.5)


## Single frame of a sheet as its own texture (cached AtlasTexture).
func frame_texture(id: String, index: int = 0) -> Texture2D:
	var key := "%s#%d" % [id, index]
	if _atlas.has(key):
		return _atlas[key]
	var tex := texture(id)
	if frame_count(id) <= 1:
		_atlas[key] = tex
		return tex
	var fs := frame_size(id)
	var hf := hframes(id)
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(Vector2(index % hf, floori(float(index) / hf)) * fs, fs)
	_atlas[key] = at
	return at


## SpriteFrames built from the manifest's animation table (cached).
func sprite_frames(id: String) -> SpriteFrames:
	if _frames.has(id):
		return _frames[id]
	var d := def(id)
	var sf := SpriteFrames.new()
	var anims: Dictionary = d.get("anims", {})
	if anims.is_empty():
		anims = {"default": {"frames": range(frame_count(id)), "fps": 8.0, "loop": true}}
	for anim_name in anims:
		var a: Dictionary = anims[anim_name]
		if not sf.has_animation(anim_name):
			sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(a.get("fps", 8.0)))
		sf.set_animation_loop(anim_name, bool(a.get("loop", true)))
		for idx in a.get("frames", [0]):
			sf.add_frame(anim_name, frame_texture(id, int(idx)))
	if sf.has_animation("default") and not anims.has("default"):
		sf.remove_animation("default")
	_frames[id] = sf
	return sf


## Animated sprite whose node position is the manifest "origin" pixel.
func make_sprite(id: String, anim: String = "") -> AnimatedSprite2D:
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sprite_frames(id)
	spr.centered = false
	spr.offset = -origin_of(id)
	var s := scale_of(id)
	spr.scale = Vector2(s, s)
	if s < 1.0 or bool(def(id).get("smooth", false)):
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var names := spr.sprite_frames.get_animation_names()
	if anim == "" and names.size() > 0:
		anim = names[0]
	if anim != "":
		spr.play(anim)
	return spr


## Static sprite of one frame, positioned by origin.
func make_static(id: String, index: int = 0) -> Sprite2D:
	var spr := Sprite2D.new()
	spr.texture = frame_texture(id, index)
	spr.centered = false
	spr.offset = -origin_of(id)
	var s := scale_of(id)
	spr.scale = Vector2(s, s)
	if s < 1.0 or bool(def(id).get("smooth", false)):
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return spr


## A named point from the manifest, relative to the sprite origin, in screen px.
func point(id: String, point_name: String) -> Vector2:
	var pts: Dictionary = def(id).get("points", {})
	if not pts.has(point_name):
		return Vector2.ZERO
	return (pts[point_name] - origin_of(id)) * scale_of(id)


## On-screen height of a sprite above its origin (used for health bars etc.).
func height_above_origin(id: String) -> float:
	return origin_of(id).y * scale_of(id)


func margin_of(id: String) -> int:
	return int(def(id).get("margin", 0))


func font() -> Font:
	if _font:
		return _font
	var path: String = Manifest.FONTS.get("main", "")
	if path != "" and ResourceLoader.exists(path):
		var f = load(path)
		if f is FontFile:
			f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			f.hinting = TextServer.HINTING_NONE
			f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			f.generate_mipmaps = false
			# v0.8.6: never ask the OS for a glyph. The font has no ellipsis, so every trimmed label
			# (most part rows) went looking through the system's fonts for one each time it was
			# laid out: about 1 ms a label, most of a hub rebuild. Without it, trimmed text ends in
			# three of the font's own dots.
			f.allow_system_fallback = false
		_font = f
	if _font == null:
		_font = ThemeDB.fallback_font
	# fallback fonts fill in glyphs the main font lacks (the ◆ Energy Sprinkles mark)
	var fb_path: String = Manifest.FONTS.get("fallback", "")
	if fb_path != "" and ResourceLoader.exists(fb_path) and _font is FontFile:
		var fb = load(fb_path)
		if fb is FontFile and not _font.fallbacks.has(fb):
			fb.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			fb.hinting = TextServer.HINTING_NONE
			fb.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			fb.allow_system_fallback = false
			var list: Array[Font] = _font.fallbacks.duplicate()
			list.append(fb)
			_font.fallbacks = list
	return _font


func sound_path(id: String) -> String:
	return Manifest.SOUNDS.get(id, "")


func _missing_texture(d: Dictionary) -> Texture2D:
	var fw := 32 * int(d.get("hframes", 1))
	var fh := 32 * int(d.get("vframes", 1))
	var img := Image.create(fw, fh, false, Image.FORMAT_RGBA8)
	for y in fh:
		for x in fw:
			var on := (floori(x / 4.0) + floori(y / 4.0)) % 2 == 0
			img.set_pixel(x, y, Color(1, 0, 1) if on else Color(0, 0, 0))
	return ImageTexture.create_from_image(img)


func _exit_tree() -> void:
	_atlas.clear()
	_frames.clear()
	_textures.clear()
	_font = null
	ItemDB.TIERS = null
	UITheme._theme = null
	GunRig._arm_frames_cache = null
	GunRig._materials.clear()
	Enemy._rim_shader = null

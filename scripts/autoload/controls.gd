extends Node
## Registers the game's input actions at startup so the project runs without
## touching Project Settings > Input Map. Any action you define there yourself
## takes priority (it is left untouched).

func _ready() -> void:
	_add("fire", [_mouse(MOUSE_BUTTON_LEFT), _key(KEY_SPACE)])
	_add("extract", [_key(KEY_E)])
	_add("remote", [_key(KEY_R)])                         # v0.7.3: Shoggoth Remote Control
	_add("guide", [_key(KEY_F1)])                         # v0.7.4: the guide (the wiki)
	_add("eightball", [_key(KEY_B)])                      # v0.7.7: the Magic 8-Ball on / off
	_add("meter", [_key(KEY_M)])                          # v0.9.71: the damage meter: show / hide
	_add("meter_tab", [_key(KEY_N)])                      #          all damage / on bosses
	_add("meter_view", [_key(KEY_V)])                     #          by channel / by fuel
	_add("hud_size", [_key(KEY_H)])                       # v0.9.22: the run's stat window, big or small
	_add("aim_up", [_key(KEY_W), _key(KEY_UP)])
	_add("aim_down", [_key(KEY_S), _key(KEY_DOWN)])
	_add("pause", [_key(KEY_ESCAPE), _key(KEY_P)])
	_add("status", [_key(KEY_TAB), _key(KEY_C)])          # flamethrower status sheet
	_add("swap_next", [_key(KEY_Q), _wheel(MOUSE_BUTTON_WHEEL_DOWN)])
	_add("swap_prev", [_wheel(MOUSE_BUTTON_WHEEL_UP)])
	_add("tank_1", [_key(KEY_1)])
	_add("tank_2", [_key(KEY_2)])
	_add("tank_3", [_key(KEY_3)])
	_add("tank_4", [_key(KEY_4)])                         # v0.4: up to four mounts
	_set_cursor()


func _add(action: String, events: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for e in events:
		InputMap.action_add_event(action, e)


func _key(k: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	return e


func _mouse(b: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = b
	return e


func _wheel(b: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = b
	return e


func _set_cursor() -> void:
	var d := Art.def("ui_cursor")
	if d.is_empty() or DisplayServer.get_name() == "headless":
		return
	var tex := Art.texture("ui_cursor")
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_ARROW, d.get("hotspot", Vector2.ZERO))


func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)

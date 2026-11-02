extends Node
## Drives every hub panel/action headlessly to catch runtime errors.

func _ready() -> void:
	GameState.save_path = "user://test_save.json"   # never touch the real save
	GameState.new_game()
	GameState.funds = 50000
	var hub = load("res://scenes/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().process_frame
	for slot in ["line", "tank", "nozzle", "fuel", "armor"]:
		hub._on_slot_pressed(slot)
	for f in ["", "line", "tank", "nozzle"]:
		hub._on_filter(f)
	for id in ItemDB.PARTS:
		hub._select({"kind": "blueprint", "id": id})
		hub._on_action(0)
	print("stash after crafting all: ", GameState.stash.size(), " funds ", GameState.funds)
	for id in ItemDB.FUELS:
		hub._select({"kind": "fuel", "id": id})
		hub._on_action(0)
	for id in ItemDB.ARMORS:
		hub._select({"kind": "armor", "id": id})
		hub._on_action(0)
	for id in ItemDB.UPGRADES:
		hub._select({"kind": "upgrade", "id": id})
		hub._on_action(0)
		hub._on_action(0)
	var crafted = GameState.stash[GameState.stash.size() - 1]
	hub._select({"kind": "item", "uid": crafted["uid"]})
	hub._on_action(0)   # equip
	var other = GameState.stash[3]
	hub._select({"kind": "item", "uid": other["uid"]})
	hub._on_action(1)   # scrap
	await get_tree().process_frame
	print("fuel ", GameState.fuel_id, " armor ", GameState.armor_id, " upgrades ", GameState.upgrades)
	print("message: ", hub._message.text)
	print("HUB TEST DONE")
	GameState.new_game()
	get_tree().quit()

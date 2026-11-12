extends Node

## Constant defining the base directory path used for saving files (user data folder).
const AUTO_SAVE_FILE: String = "user://AUTO_SAVE.sav"
const PLAYER_SAVE_FILE: String = "user://PLAYER_SAVE.sav"

## Signal emitted when the game state has been successfully saved to disk.
signal game_saved
## Signal emitted when the game state has been successfully loaded from disk.
signal game_loaded
## Signal emitted when the lever change state
signal lever_state_changed(lever_id: String, is_active: bool)

@onready var inventory_resource: Inventory = preload("res://UI/Scenes/player_inventory.tres")

## Dictionary structuring the default save data, containing player stats and current scene path.
var save_data: Dictionary = {
	"player": {
		"hp": 6,
		"max_hp": 6,
		"mana": 20,
		"max_mana": 20,
		"pos_x": 0.0,
		"pos_y": 0.0
	},
	"inventory": [],
	"scene_path": "",
	"scene_music_path": "",
	"dungeon": {
		"is_in_dungeon": false,
		"contamination_level": 0.0,
		"max_contamination": 2000.0,
		"contamination_rate": 10.0,
		"current_zone": 1,
		"bonus_time_from_potions": 0.0,
		"return_scene_path": "",
		"return_spawn_name": ""
	},
	"tables": {},
	"doors": {},
	"chests": {},
	"levers": {},
	"trash_bins": {}
}

## Gathers current player and scene data, serializes the dictionary to JSON, and writes it to the save file.
func save(is_manual: bool = false) -> void:
	update_player_data()
	update_inventory_data()
	update_scene_data()
	update_dungeon_data()
	update_tables_data()
	update_doors_data()
	update_chests_data()
	update_levers_data()
	update_trash_bins_data()
	
	var target_path = PLAYER_SAVE_FILE if is_manual else AUTO_SAVE_FILE
	var file := FileAccess.open(target_path, FileAccess.WRITE)
	var json = JSON.stringify(save_data)
	file.store_line(json)
	
	if is_manual:
		print("[SaveManager] Zapisano grę ręcznie (PLAYER_SAVE).")
	else:
		print("[SaveManager] Wykonano autosave (AUTO_SAVE).")
		
	game_saved.emit()


func load_save_file(is_manual: bool = false) -> void:
	var target_path = PLAYER_SAVE_FILE if is_manual else AUTO_SAVE_FILE
	
	if not FileAccess.file_exists(target_path):
		print("[SaveManager] Brak pliku zapisu: ", target_path)
		return
		
	var file := FileAccess.open(target_path, FileAccess.READ)
	var json_string := file.get_line()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error == OK:
		save_data = json.get_data()
		
		PlayerManager.load_player_data(save_data)
		load_inventory_data()
		load_dungeon_data()
		
		var scene_path = save_data.get("scene_path", "")
		if scene_path != "" and ResourceLoader.exists(scene_path):
			get_tree().change_scene_to_file(scene_path)
			
		var music_path = save_data.get("scene_music_path", "")
		if music_path != "" and ResourceLoader.exists(music_path):
			var loaded_music = load(music_path) as AudioStream
			AudioManager.play_music(loaded_music, true)
		
		GameManager.change_state(GameManager.GameState.PLAYING)
		
		game_loaded.emit()
		print("[Game] Pomyślnie wczytano grę z: ", target_path)
	else:
		print("[SaveManager] Błąd parsowania pliku JSON: ", json.get_error_message())

func load() -> void:
	load_save_file(false)
	
## Updates the save_data dictionary with the player's current health, max health, and 2D world coordinates.
func update_player_data() -> void:
	var p : Player = PlayerManager.player
	if p:
		save_data["player"]["hp"] = p.hp
		save_data["player"]["max_hp"] = p.max_hp
		save_data["player"]["mana"] = p.mana
		save_data["player"]["max_mana"] = p.max_mana
		save_data["player"]["pos_x"] = p.global_position.x
		save_data["player"]["pos_y"] = p.global_position.y


func update_inventory_data() -> void:
	if not PlayerManager.player or not PlayerManager.player.inv:
		return

	var inventory: Inventory = PlayerManager.player.inv
	var serialized_items = []

	for slot in inventory.items:
		if slot and slot.item != null and slot.count > 0:
			serialized_items.append({
				"item_path": slot.item.resource_path,
				"count": slot.count
			})
		else:
			serialized_items.append({
				"item_path": "",
				"count": 0
			})
			
	save_data["inventory"] = serialized_items


func load_inventory_data() -> void:
	var inventory = inventory_resource
	var saved_inventory = save_data.get("inventory", [])

	for i in range(inventory.items.size()):
		inventory.items[i] = ItemStack.new(null, 0)

	for i in range(min(saved_inventory.size(), inventory.items.size())):
		var slot_data = saved_inventory[i]
		var item_path = slot_data.get("item_path", "")
		var count = slot_data.get("count", 0)

		if item_path != "" and ResourceLoader.exists(item_path):
			var loaded_item = load(item_path) as Item
			if loaded_item:
				inventory.items[i] = ItemStack.new(loaded_item, count)

	inventory.inventory_updated.emit()


func update_dungeon_data() -> void:
	save_data["dungeon"]["is_in_dungeon"] = DungeonManager.is_in_dungeon
	save_data["dungeon"]["contamination_level"] = DungeonManager.contamination_level
	save_data["dungeon"]["max_contamination"] = DungeonManager.max_contamination
	save_data["dungeon"]["contamination_rate"] = DungeonManager.contamination_rate
	save_data["dungeon"]["current_zone"] = DungeonManager.current_zone
	save_data["dungeon"]["bonus_time_from_potions"] = DungeonManager.bonus_minutes_from_potions
	save_data["dungeon"]["return_scene_path"] = DungeonManager.return_scene_path
	save_data["dungeon"]["return_spawn_name"] = DungeonManager.return_spawn_name


func load_dungeon_data() -> void:
	var dungeon_data = save_data.get("dungeon", {})
	var in_dungeon = dungeon_data.get("is_in_dungeon", false)
	var cont_level = dungeon_data.get("contamination_level", 0.0)
	var max_cont = dungeon_data.get("max_contamination", 2000.0)
	var cont_rate = dungeon_data.get("contamination_rate", 10.0)
	var zone = dungeon_data.get("current_zone", 1)
	var bonus_time = dungeon_data.get("bonus_time_from_potions", 0.0)
	DungeonManager.return_scene_path = dungeon_data.get("return_scene_path", "res://Playground.tscn")
	DungeonManager.return_spawn_name = dungeon_data.get("return_spawn_name", "SpawnFromCave")
	
	if in_dungeon:
		DungeonManager.load_dungeon_state(true, cont_level, max_cont, zone, bonus_time)
	else:
		DungeonManager.load_dungeon_state(false, 0.0, max_cont, 1, bonus_time)


## Updates the save_data dictionary with the file path of the currently active scene tree node.
func update_scene_data() -> void:
	var current_scene = get_tree().current_scene
	if current_scene:
		save_data["scene_path"] = current_scene.scene_file_path
	
	if AudioManager.current_level_music:
		save_data["scene_music_path"] = AudioManager.current_level_music.resource_path
	else:
		save_data["scene_music_path"] = ""


func update_tables_data() -> void:
	var tables_dict = save_data.get("tables", {})
	var tables = get_tree().get_nodes_in_group("saved_tables")
	for table in tables:
		var t_data = {
			"current_level_index": table.current_level_index,
			"is_fully_completed": table.is_fully_completed
		}
		
		if "deposited_amounts" in table:
			t_data["deposited_amounts"] = table.deposited_amounts
		elif "deposited_amount" in table:
			t_data["deposited_amount"] = table.deposited_amount
			
		tables_dict[table.name] = t_data
		
	save_data["tables"] = tables_dict


func update_doors_data() -> void:
	var doors_dict = save_data.get("doors", {})
	var doors = get_tree().get_nodes_in_group("saved_doors")
	
	for door in doors:
		var d_data = {
			"is_opened": door.is_opened,
			"current_deposited": door.current_deposited
		}
		doors_dict[door.name] = d_data
		
	save_data["doors"] = doors_dict


func update_chests_data() -> void:
	var chests_dict = save_data.get("chests", {})
	var chests = get_tree().get_nodes_in_group("saved_chests")
	
	for chest in chests:
		var c_data = {
			"is_opened": chest.is_opened
		}
		chests_dict[chest.name] = c_data
		
	save_data["chests"] = chests_dict


func update_levers_data() -> void:
	var levers_dict = save_data.get("levers", {})
	var levers = get_tree().get_nodes_in_group("saved_levers")
	
	for lever in levers:
		if lever.lever_id != "":
			levers_dict[lever.lever_id] = lever.is_active
			
	save_data["levers"] = levers_dict


func set_lever_state(lever_id: String, is_active: bool) -> void:
	if not save_data.has("levers"):
		save_data["levers"] = {}
	save_data["levers"][lever_id] = is_active
	lever_state_changed.emit(lever_id, is_active)


func get_lever_state(lever_id: String) -> bool:
	var levers_dict = save_data.get("levers", {})
	return levers_dict.get(lever_id, false)


func update_trash_bins_data() -> void:
	var bins_dict = save_data.get("trash_bins", {})
	var bins = get_tree().get_nodes_in_group("saved_trash_bins")

	for bin in bins:
		bins_dict[bin.name] = {
			"current_deposited_total": bin.current_deposited_total
		}

	save_data["trash_bins"] = bins_dict
	
func reset_save_data() -> void:
	save_data = {
		"player": {
			"hp": 6,
			"max_hp": 6,
			"mana": 20,
			"max_mana": 20,
			"pos_x": 0.0,
			"pos_y": 0.0
		},
		"inventory": [],
		"scene_path": "",
		"scene_music_path": "",
		"dungeon": {
			"is_in_dungeon": false,
			"contamination_level": 0.0,
			"max_contamination": 2000.0,
			"contamination_rate": 10.0,
			"current_zone": 1,
			"bonus_time_from_potions": 0.0,
			"return_scene_path": "",
			"return_spawn_name": ""
		},
		"tables": {},
		"doors": {},
		"chests": {},
		"levers": {}
	}
	
	if DungeonManager:
		DungeonManager.exit_dungeon()
		DungeonManager.bonus_minutes_from_potions = 0.0
		DungeonManager.max_contamination = DungeonManager.base_max_contamination
		DungeonManager.update_contamination_rate_for_zone()

	print("[SaveManager] Wyczyszczono dane zapisu do stanu początkowego nowej gry.")

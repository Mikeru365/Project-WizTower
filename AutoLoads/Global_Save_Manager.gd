extends Node

## Constant defining the base directory path used for saving files (user data folder).
const FILE_PATH: String = "user://"

## Signal emitted when the game state has been successfully saved to disk.
signal game_saved
## Signal emitted when the game state has been successfully loaded from disk.
signal game_loaded

## Dictionary structuring the default save data, containing player stats and current scene path.
var save_data: Dictionary = {
	"player": {
		"hp": 6,
		"max_hp": 6,
		"pos_x": 0.0,
		"pos_y": 0.0
	},
	"scene_path": ""
	
}

## Gathers current player and scene data, serializes the dictionary to JSON, and writes it to the save file.
func save() -> void:
	update_player_data()
	update_scene_data()
	var file := FileAccess.open( FILE_PATH + "SAVE.sav", FileAccess.WRITE)
	var json = JSON.stringify( save_data )
	file.store_line( json )
	game_saved.emit()
	
	pass


## Reads the save file from disk, parses its JSON content, restores player data, changes scene, and resumes play.
func load() -> void:
	var full_path = FILE_PATH + "SAVE.sav"
	
	if not FileAccess.file_exists(full_path):
		print("Brak pliku zapisu!")
		return
		
	var file := FileAccess.open(full_path, FileAccess.READ)
	var json_string := file.get_line()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error == OK:
		save_data = json.get_data()
		
		PlayerManager.load_player_data(save_data)
		
		var scene_path = save_data.get("scene_path", "")
		if scene_path != "" and ResourceLoader.exists(scene_path):
			get_tree().change_scene_to_file(scene_path)
			
		GameManager.change_state(GameManager.GameState.PLAYING)
		
		game_loaded.emit()
		print("Gra została wczytana pomyślnie!")
	else:
		print("Błąd parsowania pliku JSON: ", json.get_error_message())
		

## Updates the save_data dictionary with the player's current health, max health, and 2D world coordinates.
func update_player_data() -> void:
	var p : Player = PlayerManager.player
	save_data["player"]["hp"] = p.hp
	save_data["player"]["max_hp"] = p.max_hp
	save_data["player"]["pos_x"] = p.global_position.x
	save_data["player"]["pos_y"] = p.global_position.y
	

## Updates the save_data dictionary with the file path of the currently active scene tree node.
func update_scene_data() -> void:
	var current_scene = get_tree().current_scene
	if current_scene:
		save_data["scene_path"] = current_scene.scene_file_path
	

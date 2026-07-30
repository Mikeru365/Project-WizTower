extends Node

const FILE_PATH: String = "user://"

signal game_saved
signal game_loaded

var save_data: Dictionary = {
	"player": {
		"hp": 6,
		"max_hp": 6,
		"pos_x": 0.0,
		"pos_y": 0.0
	},
	"scene_path": ""
	
}

func save() -> void:
	update_player_data()
	update_scene_data()
	var file := FileAccess.open( FILE_PATH + "SAVE.sav", FileAccess.WRITE)
	var json = JSON.stringify( save_data )
	file.store_line( json )
	game_saved.emit()
	
	pass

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
		
		# 1. Przekazujemy dane do PlayerManagera (ustawi HP i zapamięta pozycję)
		PlayerManager.load_player_data(save_data)
		
		# 2. Zmieniamy scenę na tę z zapisu
		var scene_path = save_data.get("scene_path", "")
		if scene_path != "" and ResourceLoader.exists(scene_path):
			get_tree().change_scene_to_file(scene_path)
			
		# 3. Zmieniamy stan gry na PLAYING
		GameManager.change_state(GameManager.GameState.PLAYING)
		
		game_loaded.emit()
		print("Gra została wczytana pomyślnie!")
	else:
		print("Błąd parsowania pliku JSON: ", json.get_error_message())
		
func update_player_data() -> void:
	var p : Player = PlayerManager.player
	save_data["player"]["hp"] = p.hp
	save_data["player"]["max_hp"] = p.max_hp
	save_data["player"]["pos_x"] = p.global_position.x
	save_data["player"]["pos_y"] = p.global_position.y
	
func update_scene_data() -> void:
	var current_scene = get_tree().current_scene
	if current_scene:
		save_data["scene_path"] = current_scene.scene_file_path
	
	
	
	

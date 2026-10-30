extends Node

## Signal emitted when the bounding area of the current tilemap changes, passing the new boundary coordinates.
signal TileMapBoundsChanged(bounds: Array[Vector2])
## Signal emitted when the process of loading a new level starts.
signal level_load_started
## Signal emitted once a new level has successfully finished loading and initialization.
signal level_loaded

## Array storing the bounding vectors (min and max limits) of the active tilemap.
var current_tilemap_bounds: Array[Vector2] = []
## String identifier representing the target spawn point name for the player in the new level.
var target_spawn_name: String = ""
## Boolean flag indicating whether a saved game state is currently being loaded.
var is_loading_save: bool = false


## Called automatically by the Godot engine when the node enters the scene tree.
func _ready() -> void:
	await get_tree().process_frame


## Updates the current tilemap bounds and emits the TileMapBoundsChanged signal.
## [param bounds]: The new array of Vector2 coordinates defining the tilemap boundaries.
func ChangedTileMapBounds(bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = bounds
	TileMapBoundsChanged.emit(bounds)


## Asynchronously loads a new level scene file, pauses the game during transition, and manages spawn points.
## [param level_path]: The file path to the target scene (.tscn) to be loaded.
## [param spawn_name]: The name of the marker or node where the player should spawn.
func load_new_level(level_path: String, spawn_name: String, target_music: AudioStream = null) -> void:
	get_tree().paused = true
	target_spawn_name = spawn_name
	level_load_started.emit()
	
	SaveManager.update_tables_data()
	SaveManager.update_doors_data()
	SaveManager.update_chests_data()
	SaveManager.update_levers_data()
	
	if target_music != null:
		AudioManager.play_music(target_music, true)
		SaveManager.save_data["scene_music_path"] = target_music.resource_path
	else:
		if AudioManager.current_level_music:
			SaveManager.save_data["scene_music_path"] = AudioManager.current_level_music.resource_path
		else:
			SaveManager.save_data["scene_music_path"] = ""
			
	SaveManager.save(false)
	print("[LevelManager] Wykonano automatyczny zapis gry", level_path)

	await get_tree().create_timer(0.1).timeout
	
	var error = get_tree().change_scene_to_file(level_path)
	if error != OK:
		print("[LevelManager] Błąd podczas ładowania sceny: ", level_path)
		get_tree().paused = false
		return
	
	await get_tree().process_frame
	get_tree().paused = false
	level_loaded.emit()

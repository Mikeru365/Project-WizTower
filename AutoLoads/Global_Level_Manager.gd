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
	# Wait for one frame to ensure everything is properly initialized before proceeding.
	await get_tree().process_frame


## Updates the current tilemap bounds and emits the TileMapBoundsChanged signal.
## [param bounds]: The new array of Vector2 coordinates defining the tilemap boundaries.
func ChangedTileMapBounds(bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = bounds
	TileMapBoundsChanged.emit(bounds)


## Asynchronously loads a new level scene file, pauses the game during transition, and manages spawn points.
## [param level_path]: The file path to the target scene (.tscn) to be loaded.
## [param spawn_name]: The name of the marker or node where the player should spawn.
func load_new_level(level_path: String, spawn_name: String) -> void:
	# Pause the game tree to prevent actions while transitioning levels.
	get_tree().paused = true
	target_spawn_name = spawn_name
	level_load_started.emit()
	
	SaveManager.update_tables_data()
	SaveManager.update_doors_data()
	SaveManager.update_chests_data()
	SaveManager.update_levers_data()
	
	# Wait briefly to allow any cleanup or loading indicators to display.
	await get_tree().create_timer(0.1).timeout
	
	# Attempt to change the current scene to the specified file path.
	var error = get_tree().change_scene_to_file(level_path)
	if error != OK:
		print("[LevelManager] Błąd podczas ładowania sceny: ", level_path)
		# Resume the game if loading failed right away.
		get_tree().paused = false
		return
	
	# Wait for the next frame for the new scene to enter the tree, then unpause.
	await get_tree().process_frame
	get_tree().paused = false
	level_loaded.emit()

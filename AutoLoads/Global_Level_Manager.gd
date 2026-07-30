extends Node

signal TileMapBoundsChanged(bounds: Array[Vector2])
signal level_load_started
signal level_loaded

var current_tilemap_bounds: Array[Vector2] = []
var target_spawn_name: String = ""
var is_loading_save: bool = false

func _ready() -> void:
	await get_tree().process_frame

# Rejestracja granic nowej mapy
func ChangedTileMapBounds(bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = bounds
	TileMapBoundsChanged.emit(bounds)

# Główna funkcja przejścia do nowej sceny / poziomu
func load_new_level(level_path: String, spawn_name: String) -> void:
	get_tree().paused = true
	target_spawn_name = spawn_name
	level_load_started.emit()
	
	# Opcjonalnie: Tutaj możesz dodać efekt Fade-Out (np. AnimationPlayer/ColorRect)
	await get_tree().create_timer(0.1).timeout
	
	# Zmiana sceny
	var error = get_tree().change_scene_to_file(level_path)
	if error != OK:
		print("[LevelManager] Błąd podczas ładowania sceny: ", level_path)
		get_tree().paused = false
		return
	
	await get_tree().process_frame
	get_tree().paused = false
	level_loaded.emit()

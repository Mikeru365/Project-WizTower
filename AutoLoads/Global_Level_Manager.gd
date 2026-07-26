extends Node

signal level_load_started
signal level_loaded
signal TileMapBoundsChanged(bounds: Array[Vector2])

var current_tilemap_bounds: Array[Vector2] = []
var target_spawn_name: String = ""

var current_level_path: String = ""

func load_level(level_path: String, spawn_point_name: String) -> void:
	target_spawn_name = spawn_point_name
	current_level_path = level_path
	level_load_started.emit()
	get_tree().change_scene_to_file.call_deferred(level_path)

func ChangedTileMapBounds(bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = bounds
	TileMapBoundsChanged.emit(bounds)

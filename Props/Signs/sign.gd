class_name Sign extends StaticBody2D

@export_category("Table UI")
@export var sign_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D
@export var detection_range: float = 15.0

@export_category("Tutorial Content")
@export_multiline var tutorial_text: String = ""
@export var keyboard_sprite: Texture2D
@export var xbox_nintendo_sprite: Texture2D
@export var playstation_sprite: Texture2D

var player_in_range: bool = false
var instantiated_ui: Node = null

func _process(_delta: float) -> void:
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	
	if distance <= detection_range and not player_in_range:
		player_in_range = true
		show_table_ui()
	elif distance > detection_range and player_in_range:
		player_in_range = false
		hide_table_ui()

func show_table_ui() -> void:
	instantiated_ui = sign_ui_scene.instantiate()
	ui_spawn_position.add_child(instantiated_ui)
	instantiated_ui.setup(tutorial_text, keyboard_sprite, xbox_nintendo_sprite, playstation_sprite)

func hide_table_ui() -> void:
	instantiated_ui.queue_free()
	instantiated_ui = null

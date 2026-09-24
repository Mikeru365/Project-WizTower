class_name LeverDoor extends StaticBody2D

@export_category("Logic")
@export var required_lever_ids: Array[String]

@export_category("Visuals")
@export var connection_color: Color = Color.WHITE

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var color_indicator: Sprite2D = $ColorIndicator

var is_opened: bool = false

func _ready() -> void:
	color_indicator.modulate = connection_color
	SaveManager.lever_state_changed.connect(_on_any_lever_toggled)
	check_levers(true)

func _on_any_lever_toggled(_lever_id: String, _is_active: bool) -> void:
	check_levers(false)

func check_levers(is_initial_load: bool) -> void:
	var all_active = true
	
	for l_id in required_lever_ids:
		if not SaveManager.get_lever_state(l_id):
			all_active = false
			break
			
	if all_active and not is_opened:
		open_door(is_initial_load)
	elif not all_active and is_opened:
		close_door(is_initial_load)

func open_door(instant: bool = false) -> void:
	is_opened = true
	collision_shape.set_deferred("disabled", true)
	animation_player.play("open")
	
	if instant:
		animation_player.seek(animation_player.current_animation_length, true)

func close_door(instant: bool = false) -> void:
	is_opened = false
	collision_shape.set_deferred("disabled", false)
	animation_player.play_backwards("open")
	
	if instant:
		animation_player.seek(0, true)

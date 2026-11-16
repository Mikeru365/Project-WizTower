class_name Lever extends StaticBody2D

@export_category("Identity")
@export var lever_id: String = ""

@export_category("Visuals")
@export var connection_color: Color = Color.WHITE

@export_category("Detection")
@export var detection_range: float = 15.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer 
@onready var color_indicator: Sprite2D = $ColorIndicator

const OPEN_SFX = preload("res://SFX/Props/03_crate_open_1.wav")

var is_active: bool = false
var player_in_range: bool = false

func _ready() -> void:
	add_to_group("saved_levers") 
	
	color_indicator.modulate = connection_color
		
	is_active = SaveManager.get_lever_state(lever_id)
	
	if is_active:
		animation_player.play("on")
		animation_player.seek(animation_player.current_animation_length, true)

func _process(_delta: float) -> void:
	if not PlayerManager.player:
		return
		
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	player_in_range = distance <= detection_range

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interaction"):
		toggle_lever()

func toggle_lever() -> void:
	is_active = !is_active
	
	if is_active:
		AudioManager.play_sfx(OPEN_SFX)
		animation_player.play("on")
	else:
		AudioManager.play_sfx(OPEN_SFX)
		animation_player.play("off")
		
	SaveManager.set_lever_state(lever_id, is_active)

class_name Chest extends StaticBody2D

@export_category("Loot")
@export var item_to_drop: Item
@export var drop_count: int = 1
@export var drop_scene: PackedScene

@export_category("Detection")
@export var detection_range: float = 15.0

const OPEN_SFX = preload("res://SFX/Props/01_chest_open_3.wav")

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var is_opened: bool = false
var player_in_range: bool = false

func _ready() -> void:
	add_to_group("saved_chests")
	load_chest_data()

func load_chest_data() -> void:
	var chests_data = SaveManager.save_data.get("chests", {})
	
	if chests_data.has(name):
		var my_data = chests_data[name]
		is_opened = my_data.get("is_opened", false)
		
		if is_opened:
			animation_player.play("open")
			animation_player.seek(animation_player.current_animation_length, true)

func _process(_delta: float) -> void:
	if is_opened or not PlayerManager.player:
		return
		
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	player_in_range = distance <= detection_range

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and not is_opened:
		if event.is_action_pressed("interaction"):
			open_chest()

func open_chest() -> void:
	is_opened = true
	AudioManager.play_sfx(OPEN_SFX)
	animation_player.play("open")
	spawn_loot()

func spawn_loot() -> void:
	if not drop_scene or not item_to_drop:
		print("Błąd: Skrzynka nie ma przypisanego przedmiotu lub sceny drop_scene!")
		return
		
	var loot = drop_scene.instantiate() as Pickup_Area
	
	loot.item = item_to_drop
	loot.count = drop_count
	
	var player_pos = PlayerManager.player.global_position
	var spawn_direction: Vector2
	
	if player_pos.x > global_position.x:
		spawn_direction = Vector2.LEFT
	elif player_pos.x < global_position.x:
		spawn_direction = Vector2.RIGHT
	else:
		spawn_direction = Vector2.LEFT if randf() > 0.5 else Vector2.RIGHT
	
	var drop_distance: float = 15.0
	loot.global_position = global_position + (spawn_direction * drop_distance)
	
	get_tree().current_scene.add_child(loot)

class_name KeyRequiermentDoors extends StaticBody2D

@export_category("Requirements")
@export var required_item: Item
@export var required_count: int = 5

@export_category("UIDisplay")
@export var door_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D

@export_category("Detection")
@export var detection_range: float = 50.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer

const OPEN_SFX = preload("res://SFX/Props/05_door_open_2.mp3")

var is_opened: bool = false
var player_in_range: bool = false
var instantiated_ui: Node = null
var current_deposited: int = 0 

func _ready() -> void:
	add_to_group("saved_doors")
	load_door_data()

func load_door_data() -> void:
	var doors_data = SaveManager.save_data.get("doors", {})
	
	if doors_data.has(name):
		var my_data = doors_data[name]
		is_opened = my_data.get("is_opened", false)
		current_deposited = int(my_data.get("current_deposited", 0))
		
		if is_opened:
			$CollisionShape2D.set_deferred("disabled", true)
			animation_player.play("open")
			animation_player.seek(animation_player.current_animation_length, true)

func _process(_delta: float) -> void:
	if is_opened or not PlayerManager.player:
		return
		
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	
	if distance <= detection_range and not player_in_range:
		player_in_range = true
		show_door_ui()
	elif distance > detection_range and player_in_range:
		player_in_range = false
		hide_door_ui()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and not is_opened:
		if event.is_action_pressed("interaction"):
			try_interact_with_door()

func show_door_ui() -> void:
	instantiated_ui = door_ui_scene.instantiate()
	ui_spawn_position.add_child(instantiated_ui)
	update_ui_values()

func hide_door_ui() -> void:
	instantiated_ui.queue_free()
	instantiated_ui = null

func update_ui_values() -> void:
	instantiated_ui.setup(required_item, current_deposited, required_count)

func get_player_item_count() -> int:
	var inventory: Inventory = PlayerManager.player.inv
		
	var total_count = 0
	for slot in inventory.items:
		if slot and slot.item == required_item:
			total_count += slot.count
			
	return total_count

func try_interact_with_door() -> void:
	var inventory: Inventory = PlayerManager.player.inv
		
	var player_count = get_player_item_count()
	var amount_needed = required_count - current_deposited
	
	if player_count > 0 and amount_needed > 0:
		var amount_to_transfer = min(player_count, amount_needed)
		
		inventory.remove_item(required_item, amount_to_transfer)
		
		current_deposited += amount_to_transfer
		update_ui_values()

	if current_deposited >= required_count:
		open_door()

func open_door() -> void:
	is_opened = true
	AudioManager.play_sfx(OPEN_SFX)
	$CollisionShape2D.set_deferred("disabled", true)
	hide_door_ui()
	play_open_animation()

func play_open_animation() -> void:
	animation_player.play("open")

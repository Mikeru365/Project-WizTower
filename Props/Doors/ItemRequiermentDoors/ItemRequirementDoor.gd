class_name ItemRequirementDoor extends StaticBody2D

@export_category("Requirements")
@export var required_item: Item
@export var required_count: int = 5

@export_category("UIDisplay")
@export var door_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D

@export_category("Detection")
@export var detection_range: float = 50.0

var is_opened: bool = false
var player_in_range: bool = false
var instantiated_ui: Node = null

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
			try_open_door()

func show_door_ui() -> void:
	instantiated_ui = door_ui_scene.instantiate()
	
	if ui_spawn_position:
		ui_spawn_position.add_child(instantiated_ui)
	else:
		add_child(instantiated_ui)
		
	update_ui_values()

func hide_door_ui() -> void:
	instantiated_ui.queue_free()
	instantiated_ui = null

func update_ui_values() -> void:
	var current_amount = get_player_item_count()
	instantiated_ui.setup(required_item, current_amount, required_count)

func get_player_item_count() -> int:
	var inventory: Inventory = PlayerManager.player.inv
	if not inventory:
		return 0
		
	var total_count = 0
	# Poprawiono z 'slots' na 'items' zgodnie z Twoją klasą Inventory
	for slot in inventory.items:
		if slot and slot.item == required_item:
			total_count += slot.count
			
	return total_count

func try_open_door() -> void:
	var inventory: Inventory = PlayerManager.player.inv
	if not inventory:
		return
		
	# Używamy wbudowanej metody z klasy Inventory
	if inventory.has_count(required_item, required_count):
		is_opened = true
		
		# Używamy wbudowanej metody usuwania z klasy Inventory
		inventory.remove_item(required_item, required_count)
		
		$CollisionShape2D.set_deferred("disabled", true)
		hide_door_ui()
		queue_free()
	else:
		update_ui_values()

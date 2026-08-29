class_name AlchemicalTable extends StaticBody2D

@export_category("Table level")
@export var levels: Array[TableLevelData] = []

@export_category("Table UI")
@export var table_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D

@export_category("Other")
@export var item_pickup_scene: PackedScene = preload("res://GeneralNodes/PickupArea/PickupArea.tscn")
@export var detection_range: float = 30.0

var current_level_index: int = 0
var is_fully_completed: bool = false
var player_in_range: bool = false
var instantiated_ui: Node = null

func _process(_delta: float) -> void:
	if is_fully_completed or not PlayerManager.player:
		return
		
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	
	if distance <= detection_range and not player_in_range:
		player_in_range = true
		show_table_ui()
	elif distance > detection_range and player_in_range:
		player_in_range = false
		hide_table_ui()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and not is_fully_completed:
		if event.is_action_pressed("interaction"):
			try_progress_table()

func show_table_ui() -> void:
	instantiated_ui = table_ui_scene.instantiate()
	ui_spawn_position.add_child(instantiated_ui)
	update_ui_values()

func hide_table_ui() -> void:
	instantiated_ui.queue_free()
	instantiated_ui = null

func update_ui_values() -> void:
	var current_level_data = levels[current_level_index]
	var current_amount = get_player_item_count(current_level_data.required_item)
	
	instantiated_ui.setup(
		current_level_data.required_item,
		current_amount,
		current_level_data.required_count,
		current_level_data.reward_item,
		current_level_data.reward_count
	)

func get_player_item_count(target_item: Item) -> int:
	var total_count = 0
	for slot in PlayerManager.player.inv.items:
		if slot and slot.item == target_item:
			total_count += slot.count
	return total_count

func try_progress_table() -> void:
	if current_level_index >= levels.size():
		return
		
	var current_level_data = levels[current_level_index]
	var inventory: Inventory = PlayerManager.player.inv
		
	if inventory.has_count(current_level_data.required_item, current_level_data.required_count):
		inventory.remove_item(current_level_data.required_item, current_level_data.required_count)
		spawn_reward(current_level_data.reward_item, current_level_data.reward_count)
		
		match current_level_index:
			0:
				current_level_index = 1
			1:
				current_level_index = 2
			2:
				is_fully_completed = true
				hide_table_ui()
				return
			_:
				current_level_index += 1
				if current_level_index >= levels.size():
					is_fully_completed = true
					hide_table_ui()
					return

		update_ui_values()
	else:
		update_ui_values()

func spawn_reward(item: Item, count: int) -> void:
	var current_scene = get_tree().current_scene

	for i in range(count):
		var pickup = item_pickup_scene.instantiate()
		var random_offset = Vector2(randf_range(15, 15), randf_range(15, 15))
		pickup.global_position = global_position + random_offset
		
		pickup.item = item
		pickup.count = 1
		current_scene.add_child(pickup)

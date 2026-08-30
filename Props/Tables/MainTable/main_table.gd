class_name Main_Table extends StaticBody2D

@export_category("Table level")
@export var levels: Array[MainTableLevelData] = []

@export_category("Table UI")
@export var main_table_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D

@export_category("Other")
@export var item_pickup_scene: PackedScene = preload("res://GeneralNodes/PickupArea/PickupArea.tscn")
@export var detection_range: float = 30.0

var current_level_index: int = 0
var is_fully_completed: bool = false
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

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and not is_fully_completed:
		if event.is_action_pressed("interaction"):
			try_progress_table()

func show_table_ui() -> void:
	instantiated_ui = main_table_ui_scene.instantiate()
	ui_spawn_position.add_child(instantiated_ui)
	update_ui_values()

func hide_table_ui() -> void:
	if instantiated_ui:
		instantiated_ui.queue_free()
		instantiated_ui = null

func update_ui_values() -> void:
	if not instantiated_ui or current_level_index >= levels.size():
		return
		
	var level_data = levels[current_level_index]
	var currents: Array[int] = []
	
	for i in range(level_data.required_items.size()):
		var item = level_data.required_items[i]
		currents.append(get_player_item_count(item))
	
	instantiated_ui.setup(
		level_data.required_items,
		currents,
		level_data.required_counts,
		level_data.reward_item,
		level_data.reward_count
	)

func get_player_item_count(target_item: Item) -> int:
	if not target_item:
		return 0
	var total_count = 0
	for slot in PlayerManager.player.inv.items:
		if slot and slot.item == target_item:
			total_count += slot.count
	return total_count

func try_progress_table() -> void:
	if current_level_index >= levels.size():
		return
		
	var level_data = levels[current_level_index]
	var inventory: Inventory = PlayerManager.player.inv
	if not inventory:
		return

	var has_all_items = true
	for i in range(level_data.required_items.size()):
		var item = level_data.required_items[i]
		var required_cnt = level_data.required_counts[i]
		if not inventory.has_count(item, required_cnt):
			has_all_items = false
			break

	if has_all_items:
		for i in range(level_data.required_items.size()):
			var item = level_data.required_items[i]
			var required_cnt = level_data.required_counts[i]
			inventory.remove_item(item, required_cnt)
			
		spawn_reward(level_data.reward_item, level_data.reward_count)
		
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
		var random_offset = Vector2(randf_range(15, 15), randf_range(15, 15)) # Poprawiono zakres rozrzutu
		pickup.global_position = global_position + random_offset
		
		pickup.item = item
		pickup.count = 1
		current_scene.add_child(pickup)

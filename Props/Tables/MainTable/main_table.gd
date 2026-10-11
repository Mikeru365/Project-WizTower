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
var deposited_amounts: Array[int] = []

func _ready() -> void:
	add_to_group("saved_tables")
	init_deposited_amounts()
	load_table_data()

func load_table_data() -> void:
	var tables_data = SaveManager.save_data.get("tables", {})
	
	if tables_data.has(name):
		var my_data = tables_data[name]
		current_level_index = int(my_data.get("current_level_index", 0))
		is_fully_completed = my_data.get("is_fully_completed", false)
		
		if "deposited_amounts" in my_data:
			var loaded_array = my_data["deposited_amounts"]
			deposited_amounts.clear()
			for val in loaded_array:
				deposited_amounts.append(int(val))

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
	instantiated_ui = main_table_ui_scene.instantiate()
	ui_spawn_position.add_child(instantiated_ui)
	update_ui_values()


func hide_table_ui() -> void:
	if instantiated_ui:
		instantiated_ui.queue_free()
		instantiated_ui = null


func init_deposited_amounts() -> void:
	deposited_amounts.clear()
	if current_level_index < levels.size():
		for i in range(levels[current_level_index].required_items.size()):
			deposited_amounts.append(0)

func update_ui_values() -> void:
	if not instantiated_ui or current_level_index >= levels.size():
		return
		
	var level_data = levels[current_level_index]

	instantiated_ui.setup(
		level_data.required_items,
		deposited_amounts, 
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

	var any_item_deposited = false

	for i in range(level_data.required_items.size()):
		var item = level_data.required_items[i]
		
		var amount_needed = level_data.required_counts[i] - deposited_amounts[i]
		
		if amount_needed > 0:
			var player_has = get_player_item_count(item)
			var amount_to_deposit = min(amount_needed, player_has)
			
			if amount_to_deposit > 0:
				inventory.remove_item(item, amount_to_deposit)
				deposited_amounts[i] += amount_to_deposit
				any_item_deposited = true

	var has_all_items = true
	for i in range(level_data.required_items.size()):
		if deposited_amounts[i] < level_data.required_counts[i]:
			has_all_items = false
			break

	if has_all_items:
		spawn_reward(level_data.reward_item, level_data.reward_count)
		
		current_level_index += 1
		init_deposited_amounts()
		
		if current_level_index >= levels.size():
			is_fully_completed = true
			hide_table_ui()
			return

		update_ui_values()
	elif any_item_deposited:
		update_ui_values()

func spawn_reward(item: Item, count: int) -> void:
	var pickup = item_pickup_scene.instantiate() as Pickup_Area
	
	pickup.item = item
	pickup.count = count
	
	var player_pos = PlayerManager.player.global_position if PlayerManager.player else global_position
	var spawn_direction: Vector2
	
	if player_pos.x > global_position.x:
		spawn_direction = Vector2.LEFT
	elif player_pos.x < global_position.x:
		spawn_direction = Vector2.RIGHT
	else:
		spawn_direction = Vector2.LEFT if randf() > 0.5 else Vector2.RIGHT
	
	var drop_distance: float = 20.0
	pickup.global_position = global_position + (spawn_direction * drop_distance)
	
	get_tree().current_scene.add_child(pickup)

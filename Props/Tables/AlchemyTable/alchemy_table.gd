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
var deposited_amount: int = 0

func _ready() -> void:
	add_to_group("saved_tables")
	load_table_data()

func load_table_data() -> void:
	var tables_data = SaveManager.save_data.get("tables", {})
	
	if tables_data.has(name):
		var my_data = tables_data[name]
		current_level_index = int(my_data.get("current_level_index", 0))
		is_fully_completed = my_data.get("is_fully_completed", false)
		deposited_amount = int(my_data.get("deposited_amount", 0))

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
	if instantiated_ui:
		instantiated_ui.queue_free()
		instantiated_ui = null

func update_ui_values() -> void:
	if current_level_index >= levels.size() or not instantiated_ui:
		return
		
	var current_level_data = levels[current_level_index]

	instantiated_ui.setup(
		current_level_data.required_item,
		deposited_amount, 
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
	var amount_needed = current_level_data.required_count - deposited_amount
	var player_has = get_player_item_count(current_level_data.required_item)
	var amount_to_deposit = min(amount_needed, player_has)
	
	if amount_to_deposit > 0:
		inventory.remove_item(current_level_data.required_item, amount_to_deposit)
		deposited_amount += amount_to_deposit
		
	if deposited_amount >= current_level_data.required_count:
		spawn_reward(current_level_data.reward_item, current_level_data.reward_count)
		deposited_amount = 0
		current_level_index += 1
		
		if current_level_index >= levels.size():
			is_fully_completed = true
			hide_table_ui()
			return
			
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

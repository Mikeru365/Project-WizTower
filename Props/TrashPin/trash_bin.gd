class_name TrashBin extends StaticBody2D

@export_category("Bin Settings")
@export var target_total_count: int = 10 
@export var reward_item: Item
@export var reward_count: int = 1

@export_category("UI")
@export var trash_ui_scene: PackedScene
@export var ui_spawn_position: Marker2D
@export var item_pickup_scene: PackedScene = preload("res://GeneralNodes/PickupArea/PickupArea.tscn")
@export var detection_range: float = 30.0

var current_deposited_total: int = 0
var player_in_range: bool = false
var instantiated_ui: Node = null

func _ready() -> void:
	add_to_group("saved_tables")
	load_bin_data()

func load_bin_data() -> void:
	var tables_data = SaveManager.save_data.get("trash_bins", {})
	if tables_data.has(name):
		var my_data = tables_data[name]
		current_deposited_total = int(my_data.get("current_deposited_total", 0))

func _process(_delta: float) -> void:
	if not PlayerManager.player:
		return
		
	var distance = global_position.distance_to(PlayerManager.player.global_position)
	
	if distance <= detection_range and not player_in_range:
		player_in_range = true
	elif distance > detection_range and player_in_range:
		player_in_range = false
		hide_bin_ui()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range:
		if event.is_action_pressed("interaction"):
			if instantiated_ui:
				hide_bin_ui()
			else:
				show_bin_ui()

func show_bin_ui() -> void:
	if not trash_ui_scene:
		return
	instantiated_ui = trash_ui_scene.instantiate()
	
	if instantiated_ui.has_method("setup_bin"):
		instantiated_ui.setup_bin(self)
		
	ui_spawn_position.add_child(instantiated_ui)

func hide_bin_ui() -> void:
	if instantiated_ui:
		instantiated_ui.queue_free()
		instantiated_ui = null

# Główne wrzucanie: Przyjmuje DOWOLNY przedmiot, pod warunkiem, że ma is_craftable == true
func deposit_item(item: Item, amount: int) -> void:
	if not item or not item.is_craftable:
		print("Ten przedmiot nie jest craftowalny i nie można go wrzucić do kosza!")
		return
		
	var inventory: Inventory = PlayerManager.player.inv
	if not inventory.has_count(item, amount):
		return
		
	# Zabieramy z ekwipunku gracza
	inventory.remove_item(item, amount)
	current_deposited_total += amount
	
	print("Wrzucono do kosza: ", item.item_name, " (", amount, " szt.). Łącznie w puli: ", current_deposited_total, "/", target_total_count)
	
	# Sprawdzamy czy pula kosza się zapełniła
	if current_deposited_total >= target_total_count:
		spawn_reward()
		current_deposited_total = 0  # Resetujemy pulę (lub możesz oznaczyć kosz jako zakończony)
		
	# Odświeżamy UI kosza
	if instantiated_ui and instantiated_ui.has_method("refresh_ui"):
		instantiated_ui.refresh_ui()

func spawn_reward() -> void:
	if not reward_item:
		return
		
	var pickup = item_pickup_scene.instantiate() as Pickup_Area
	pickup.item = reward_item
	pickup.count = reward_count
	
	var player_pos = PlayerManager.player.global_position if PlayerManager.player else global_position
	var spawn_direction = Vector2.LEFT if player_pos.x > global_position.x else Vector2.RIGHT
	pickup.global_position = global_position + (spawn_direction * 20.0)
	
	get_tree().current_scene.add_child(pickup)
	print("Kosz się zapełnił! Wypuszczono nagrodę.")
	

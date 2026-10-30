class_name Main_Menu extends Control

@onready var continue_button: Button = $ButtonsContainer/ContinueButton
@onready var load_button: Button = $ButtonsContainer/LoadButton
@onready var option_button: Button = $ButtonsContainer/OptionButton
@onready var leave_button: Button = $ButtonsContainer/LeaveButton

@onready var load_submenu: VBoxContainer = $ButtonsContainer/LoadButton/LoadSubMenu
@onready var load_auto_button: Button =$ButtonsContainer/LoadButton/LoadSubMenu/LoadAutoButton
@onready var load_manual_button: Button =$ButtonsContainer/LoadButton/LoadSubMenu/LoadManualButton

const GameState = GameManager.GameState

func _ready() -> void:
	continue_button.pressed.connect(_continue_game)
	load_button.pressed.connect(_toggle_load_submenu)
	option_button.pressed.connect(_option_menu)
	leave_button.pressed.connect(_quit_game)

	load_auto_button.pressed.connect(_load_autosave)
	load_manual_button.pressed.connect(_load_player_save)
	
	if load_submenu:
		load_submenu.visible = false
		
	continue_button.grab_focus()


func _toggle_load_submenu() -> void:
	if load_submenu:
		load_submenu.visible = not load_submenu.visible
		if load_submenu.visible:
			load_auto_button.grab_focus() 


func _load_autosave() -> void:
	print("[Menu] Wczytywanie autosave...")
	SaveManager.load_save_file(false)


func _load_player_save() -> void:
	print("[Menu] Wczytywanie zapisu gracza...")
	SaveManager.load_save_file(true)


func _continue_game() -> void:
	print("[Menu] Rozpoczynanie czystej, nowej gry od zera...")
	
	if SaveManager:
		SaveManager.reset_save_data()
	
	if PlayerManager:
		PlayerManager.reset_to_default()
	
	_reset_player_inventory_to_default()
	
	GameManager.change_state(GameState.PLAYING)


func _reset_player_inventory_to_default() -> void:
	var inventory: Inventory = preload("res://UI/Scenes/player_inventory.tres")
	if inventory:
		for i in range(inventory.items.size()):
			inventory.items[i] = ItemStack.new(null, 0)
		inventory.inventory_updated.emit()
		print("[Menu] Ekwipunek został wyczyszczony do stanu początkowego.")


func _quit_game() -> void:
	get_tree().quit()
	
func _option_menu() -> void:
	GameManager.change_state(GameState.OPTIONS_MENU)

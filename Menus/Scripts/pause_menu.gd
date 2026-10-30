class_name PauseMenuUI extends CanvasLayer

@onready var resume_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $PanelContainer/MarginContainer/VBoxContainer/MainMenuButton
@onready var save_button: Button = $PanelContainer/MarginContainer/VBoxContainer/SaveButton
@onready var load_button: Button = $PanelContainer/MarginContainer/VBoxContainer/LoadButton

@onready var load_submenu: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/LoadButton/LoadSubMenu
@onready var load_auto_button: Button = $PanelContainer/MarginContainer/VBoxContainer/LoadButton/LoadSubMenu/LoadAutoButton
@onready var load_manual_button: Button = $PanelContainer/MarginContainer/VBoxContainer/LoadButton/LoadSubMenu/LoadManualButton

const GameState = GameManager.GameState

func _ready() -> void:
	resume_button.pressed.connect(_on_resume)
	main_menu_button.pressed.connect(_on_main_menu)
	save_button.pressed.connect(_save_game)
	load_button.pressed.connect(_toggle_load_submenu)

	load_auto_button.pressed.connect(_load_autosave)
	load_manual_button.pressed.connect(_load_player_save)
	
	if load_submenu:
		load_submenu.visible = false
	
	resume_button.grab_focus()


func _toggle_load_submenu() -> void:
	if load_submenu:
		load_submenu.visible = not load_submenu.visible
		if load_submenu.visible:
			load_auto_button.grab_focus()


func _load_autosave() -> void:
	print("[PauseMenu] Wczytywanie autosave...")
	SaveManager.load_save_file(false)


func _load_player_save() -> void:
	print("[PauseMenu] Wczytywanie zapisu gracza...")
	SaveManager.load_save_file(true)


func _on_resume() -> void:
	GameManager.toggle_pause()


func _on_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)
	
func _save_game() -> void:
	SaveManager.save(true)
	print("[PauseMenu] Gra została zapisana ręcznie.")

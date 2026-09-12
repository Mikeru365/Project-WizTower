class_name PauseMenuUI extends CanvasLayer

@onready var resume_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $PanelContainer/MarginContainer/VBoxContainer/MainMenuButton
@onready var save_button: Button = $PanelContainer/MarginContainer/VBoxContainer/SaveButton
@onready var load_button: Button = $PanelContainer/MarginContainer/VBoxContainer/LoadButton

const GameState = GameManager.GameState

func _ready() -> void:
	resume_button.pressed.connect(_on_resume)
	main_menu_button.pressed.connect(_on_main_menu)
	save_button.pressed.connect(_save_game)
	load_button.pressed.connect(_load_game)
	
	resume_button.grab_focus()


func _on_resume() -> void:
	GameManager.toggle_pause()


func _on_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)
	
func _save_game() -> void:
	SaveManager.save()

func _load_game() -> void:
	SaveManager.load()

	
	

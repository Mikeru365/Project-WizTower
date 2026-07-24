class_name PauseMenuUI extends CanvasLayer

@onready var resume_button: Button = $VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton

const GameState = GameManager.GameState

func _ready() -> void:
	resume_button.pressed.connect(_on_resume)
	main_menu_button.pressed.connect(_on_main_menu)
	
	resume_button.grab_focus()


func _on_resume() -> void:
	GameManager.toggle_pause()


func _on_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)

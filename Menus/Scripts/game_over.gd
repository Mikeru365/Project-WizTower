class_name Game_Over_Menu extends Control

@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton

const GameState = GameManager.GameState

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	main_menu_button.pressed.connect(_return_to_main_menu)
	main_menu_button.grab_focus()
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _return_to_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)
	pass

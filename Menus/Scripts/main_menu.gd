class_name Main_Menu extends Control

@onready var continue_button: Button = $ButtonsContainer/ContinueButton
@onready var load_button: Button = $ButtonsContainer/LoadButton
@onready var option_button: Button = $ButtonsContainer/OptionButton
@onready var leave_button: Button = $ButtonsContainer/LeaveButton

const GameState = GameManager.GameState

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	continue_button.pressed.connect(_continue_game)
	load_button.pressed.connect(_load_save_file)
	option_button.pressed.connect(_option_menu)
	leave_button.pressed.connect(_quit_game)
	continue_button.grab_focus()
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _continue_game() -> void:
	GameManager.change_state(GameState.PLAYING)
	pass
	
func _quit_game() -> void:
	get_tree().quit()
	pass
	
func _option_menu() -> void:
	GameManager.change_state(GameState.OPTIONS_MENU)
	pass
	
func _load_save_file() -> void:
	SaveManager.load()
	pass

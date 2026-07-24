class_name  Option_Menu extends Control

@onready var leave_button: Button = $LeaveButton

const GameState = GameManager.GameState

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	leave_button.pressed.connect(_leave_to_main_menu)
	leave_button.grab_focus()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _leave_to_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)
	pass

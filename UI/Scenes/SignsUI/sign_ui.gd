class_name SignUI extends Control

@export var text_label: Label
@export var icon_sprite: Sprite2D 

var tex_keyboard: Texture2D
var tex_xbox: Texture2D
var tex_ps: Texture2D

enum InputType { KEYBOARD, GAMEPAD_XBOX_NINTENDO, GAMEPAD_PS }
var current_input_type: InputType = InputType.KEYBOARD 

func setup(text: String, kb_sprite: Texture2D, xbox_sprite: Texture2D, ps_sprite: Texture2D) -> void:
	text_label.text = text
	tex_keyboard = kb_sprite
	tex_xbox = xbox_sprite
	tex_ps = ps_sprite
	
	update_visuals()

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouse:
		if current_input_type != InputType.KEYBOARD:
			current_input_type = InputType.KEYBOARD
			update_visuals()
			
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event is InputEventJoypadMotion and abs(event.axis_value) < 0.2:
			return
			
		var joy_name = Input.get_joy_name(event.device).to_lower()
		
		var new_input_type = InputType.GAMEPAD_XBOX_NINTENDO 
		
		if "ps" in joy_name or "playstation" in joy_name or "dualshock" in joy_name or "dualsense" in joy_name:
			new_input_type = InputType.GAMEPAD_PS
			
		if current_input_type != new_input_type:
			current_input_type = new_input_type
			update_visuals()

func update_visuals() -> void:
	if current_input_type == InputType.KEYBOARD:
		icon_sprite.texture = tex_keyboard
	elif current_input_type == InputType.GAMEPAD_PS:
		icon_sprite.texture = tex_ps
	else: 
		icon_sprite.texture = tex_xbox

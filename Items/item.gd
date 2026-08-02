class_name Item extends Resource

@export var item_name: String = ""
@export_multiline var description: String = ""
@export var texture: Texture2D
@export var max_stack_size: int = 5
@export var is_stackable: bool = false

func _to_string() -> String:
	return item_name

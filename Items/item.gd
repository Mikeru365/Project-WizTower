class_name Item extends Resource

@export var item_name: String = ""
@export_multiline var description: String = ""
@export var texture: Texture2D
@export var max_stack_size: int = 5
@export var is_stackable: bool = false
@export var is_instant_use: bool = false
@export var is_craftable: bool = false

func use_effect(player: Node2D) -> void:
	pass


func _to_string() -> String:
	return item_name

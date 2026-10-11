class_name Half_Heart extends Item

@export var additional_heart: int = 1

func use_effect(player: Node2D) -> void:
	player.increase_max_hp(additional_heart)

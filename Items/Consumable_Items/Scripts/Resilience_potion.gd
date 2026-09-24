class_name Resilience_Potion extends Item

@export var resiliance_up: = 1000

func use_effect(player: Node2D) -> void:
	DungeonManager.max_contamination += resiliance_up
	DungeonManager.contamination_updated.emit(DungeonManager.contamination_level, DungeonManager.max_contamination)
	pass

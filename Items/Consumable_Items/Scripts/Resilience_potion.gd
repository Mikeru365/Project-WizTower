class_name Resilience_Potion extends Item

func use_effect(player: Node2D) -> void:
	DungeonManager.add_potion_bonus()
	DungeonManager.contamination_updated.emit(DungeonManager.contamination_level, DungeonManager.max_contamination)

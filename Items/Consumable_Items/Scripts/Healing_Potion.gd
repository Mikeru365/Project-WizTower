class_name Healing_Potion extends Item

@export var heal_amount: int = 2

func use_effect(player: Node2D) -> void:
	if player.has_method("update_hp"):
		player.update_hp(heal_amount)
		print("Uleczono gracza o: ", heal_amount, " punktów HP!")

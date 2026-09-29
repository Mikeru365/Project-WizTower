extends Node

signal spell_changed(new_spell: Dictionary)

var available_spells: Array[Dictionary] = [
	{
		"name": "Fireball", 
		"scene": preload("res://Player/Spells/Fireball/Fireball.tscn"),
		"icon": preload("res://Player/Spells/Fireball/Fireball_Icon.png"),\
		"mana_cost": 5               
	}
]

var current_spell_index: int = 0

func get_current_spell() -> Dictionary:
	return available_spells[current_spell_index]

func next_spell() -> void:
	current_spell_index = (current_spell_index + 1) % available_spells.size()
	spell_changed.emit(get_current_spell())

extends Node

var player: Player

var hp: int = 2
var max_hp: int = 6

signal player_health_changed

func set_player(_player: Player) -> void:
	player = _player
	player.hp = hp
	player.max_hp = max_hp

func update_hp(amount: int) -> void:
	hp = clamp(hp + amount, 0, max_hp)
	if player:
		player.hp = hp
	player_health_changed.emit()

func set_health(current_hp: int, new_max_hp: int) -> void:
	max_hp = new_max_hp
	hp = clamp(current_hp, 0, max_hp)
	if player:
		player.hp = hp
		player.max_hp = max_hp
	player_health_changed.emit()

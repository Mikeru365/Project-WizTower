extends Node

var player: Player

var hp: int = 6
var max_hp: int = 6
var loaded_position: Vector2 = Vector2.ZERO
var has_loaded_position: bool = false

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
	
func load_player_data(data: Dictionary) -> void:
	var player_data = data.get("player", {})
	
	if not player_data.is_empty():
		var loaded_hp = player_data.get("hp", hp)
		var loaded_max_hp = player_data.get("max_hp", max_hp)

		set_health(loaded_hp, loaded_max_hp)
		
		# Zapisujemy pozycję do zmiennych pomocniczych w menedżerze
		var pos_x = player_data.get("pos_x", 0.0)
		var pos_y = player_data.get("pos_y", 0.0)
		loaded_position = Vector2(pos_x, pos_y)
		has_loaded_position = true
		
		# Jeśli gracz już istnieje na scenie, ustawiamy od razu
		if player:
			player.global_position = loaded_position

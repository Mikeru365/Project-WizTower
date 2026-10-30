extends Node

## Reference to the active Player node instance currently controlled or tracked.
var player: Player

## Current health points of the player. Defaults to 6.
var hp: int = 6
## Maximum health points capacity of the player. Defaults to 6.
var max_hp: int = 6
var mana: int = 10
var max_mana: int = 10
## The 2D world position loaded from a save file, used to restore player placement.
var loaded_position: Vector2 = Vector2.ZERO
## Flag indicating whether a valid saved position has been loaded and is pending application.
var has_loaded_position: bool = false

## Signal emitted whenever the player's mana status changes.
signal player_mana_changed
## Signal emitted whenever the player's health status changes (hp value or max_hp updates).
signal player_health_changed


## Assigns the player reference and synchronizes the manager's health values to the player node.
## [param _player]: The Player instance to link.
func set_player(_player: Player) -> void:
	player = _player
	player.hp = hp
	player.max_hp = max_hp
	player.max_hp = max_hp
	player.max_mana = max_mana
	player.mana = mana


## Modifies the player's current health by a specified amount (can be positive or negative), clamped between 0 and max_hp.
## [param amount]: The amount of health points to add or subtract.
func update_hp(amount: int) -> void:
	hp = clamp(hp + amount, 0, max_hp)
	player.hp = hp
	player_health_changed.emit()
	
	
## Sets both the current health and maximum health to new specific values, clamping hp safely.
## [param current_hp]: The target current health value.
## [param new_max_hp]: The target maximum health value.
func set_health(current_hp: int, new_max_hp: int) -> void:
	max_hp = new_max_hp
	hp = clamp(current_hp, 0, max_hp)
	player.hp = hp
	player.max_hp = max_hp
	player_health_changed.emit()
	
	
func update_mana(amount: int) -> void:
	mana = clamp(mana + amount, 0, max_mana)
	player.mana = mana
	player_mana_changed.emit()
	
	
func set_mana(current_mana: int, new_max_mana: int) -> void:
	max_mana = new_max_mana
	mana = clamp(current_mana, 0, max_mana)
	player.mana = mana
	player.max_mana = max_mana
	player_mana_changed.emit()
	
	
## Parses a dictionary containing saved game data to restore the player's health, stats, and world position.
## [param data]: The dictionary containing saved state structures.
func load_player_data(data: Dictionary) -> void:
	var player_data = data.get("player", {})
	
	if not player_data.is_empty():
		var loaded_hp = player_data.get("hp", hp)
		var loaded_max_hp = player_data.get("max_hp", max_hp)
		var loaded_mana = player_data.get("mana", mana)
		var loaded_max_mana = player_data.get("max_mana", max_mana)
		
		max_mana = loaded_max_mana
		mana = loaded_mana
		max_hp = loaded_max_hp
		hp = loaded_hp
		
		if player:
			player.mana = mana
			player.max_mana = max_mana
			player.hp = hp
			player.max_hp = max_hp
		
		var pos_x = player_data.get("pos_x", 0.0)
		var pos_y = player_data.get("pos_y", 0.0)
		loaded_position = Vector2(pos_x, pos_y)
		has_loaded_position = true
		
		if player:
			player.global_position = loaded_position
			
func reset_to_default() -> void:
	hp = 6
	max_hp = 6
	mana = 10
	max_mana = 10
	loaded_position = Vector2.ZERO
	has_loaded_position = false
	
	if player:
		player.hp = hp
		player.max_hp = max_hp
		player.mana = mana
		player.max_mana = max_mana
		player.HealthChanged.emit()
		player.ManaChanged.emit()
		
	player_health_changed.emit()
	player_mana_changed.emit()
	print("[PlayerManager] Zresetowano statysty gracza do stanu początkowego.")

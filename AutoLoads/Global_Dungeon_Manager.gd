extends Node

signal dungeon_entered
signal dungeon_exited
signal contamination_updated(current: float, max_val: float)

var is_in_dungeon: bool = false
var contamination_level: float = 0.0
@export var max_contamination: float = 2000.0
@export var contamination_rate: float = 10.0
@export var damage_interval: float = 2.0 
var damage_timer: float = 0.0

func _process(delta: float) -> void:
	if is_in_dungeon:
		if contamination_level < max_contamination:
			contamination_level = min(contamination_level + contamination_rate * delta, max_contamination)
			contamination_updated.emit(contamination_level, max_contamination)
		
		if contamination_level >= max_contamination:
			damage_timer += delta
			if damage_timer >= damage_interval:
				damage_timer = 0.0
				trigger_contamination_damage()
				
func load_dungeon_state(in_dungeon: bool, cont_level: float, max_cont: float, cont_rate: float) -> void:
	is_in_dungeon = in_dungeon
	contamination_level = cont_level
	max_contamination = max_cont
	contamination_rate = cont_rate
	damage_timer = 0.0
	contamination_updated.emit(contamination_level, max_contamination)
	if is_in_dungeon:
		dungeon_entered.emit()
	else:
		dungeon_exited.emit()

func enter_dungeon(new_rate: float) -> void:
	if is_in_dungeon:
		contamination_rate = new_rate
		print("[DungeonManager] Zmiana poziomu w dungeonie:", contamination_rate)
	else:
		is_in_dungeon = true
		contamination_level = 0.0
		damage_timer = 0.0
		contamination_rate = new_rate
		dungeon_entered.emit()
		print("[DungeonManager] Pierwsze wejście do dungeonu: Contamination_Rate ", contamination_rate)
		
	contamination_updated.emit(contamination_level, max_contamination)

func exit_dungeon() -> void:
	is_in_dungeon = false
	contamination_level = 0.0
	damage_timer = 0.0
	contamination_updated.emit(contamination_level, max_contamination)
	dungeon_exited.emit()

func trigger_contamination_damage() -> void:
	if PlayerManager.player:
		PlayerManager.player.take_contamination_damage()

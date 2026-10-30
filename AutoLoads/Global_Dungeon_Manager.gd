extends Node

signal dungeon_entered
signal dungeon_exited
signal contamination_updated(current: float, max_val: float)

var is_in_dungeon: bool = false
var contamination_level: float = 0.0
@export var base_max_contamination: float = 2000.0
var max_contamination: float = 2000.0
var contamination_rate: float = 10.0
@export var damage_interval: float = 2.0 
var damage_timer: float = 0.0
var return_scene_path: String = "res://Playground.tscn"
var return_spawn_name: String = "SpawnFromCave"
var return_music: AudioStream = null

var current_zone: int = 1
var bonus_minutes_from_potions: float = 0.0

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

func load_dungeon_state(in_dungeon: bool, cont_level: float, max_cont: float, zone: int, bonus_time: float) -> void:
	is_in_dungeon = in_dungeon
	contamination_level = cont_level
	max_contamination = max_cont
	current_zone = zone
	bonus_minutes_from_potions = bonus_time
	update_contamination_rate_for_zone()
	damage_timer = 0.0
	contamination_updated.emit(contamination_level, max_contamination)
	if is_in_dungeon:
		dungeon_entered.emit()
	else:
		dungeon_exited.emit()

func enter_dungeon(zone_level: int, custom_return_scene: String = "", custom_spawn_name: String = "", custom_music: AudioStream = null) -> void:
	current_zone = max(1, zone_level)
	update_contamination_rate_for_zone()
	
	if is_in_dungeon:
		print("[DungeonManager] Zmiana strefy/planszy wewnątrz dungeonu na: ", current_zone)
	else:
		is_in_dungeon = true
		contamination_level = 0.0
		damage_timer = 0.0

		if custom_return_scene != "":
			return_scene_path = custom_return_scene
		if custom_spawn_name != "":
			return_spawn_name = custom_spawn_name
		if custom_music != null:
			return_music = custom_music
			
		dungeon_entered.emit()
		print("[DungeonManager] Wejście aktywne! Punkt powrotu to: ", return_scene_path, " -> Spawn: ", return_spawn_name)
		
	contamination_updated.emit(contamination_level, max_contamination)

func get_base_time_for_zone(zone: int) -> float:
	match zone:
		1: return 600.0   
		2: return 60.0
		_:
			var calculated_time = 60.0 / pow(1.3, zone - 3)
			return max(5.0, calculated_time)

func update_contamination_rate_for_zone() -> void:
	var base_time = get_base_time_for_zone(current_zone)
	var total_target_time = base_time + bonus_minutes_from_potions
	
	contamination_rate = base_max_contamination / base_time
	max_contamination = contamination_rate * total_target_time

func add_potion_bonus() -> void:
	bonus_minutes_from_potions += 60.0
	update_contamination_rate_for_zone()
	
	var current_total_time = (get_base_time_for_zone(current_zone) + bonus_minutes_from_potions) / 60.0
	print("[DungeonManager] Wypito miksturę! Nowy całkowity czas w strefie ", current_zone, ": ", current_total_time, " minut")

func exit_dungeon() -> void:
	is_in_dungeon = false
	contamination_level = 0.0
	damage_timer = 0.0
	current_zone = 1
	max_contamination = base_max_contamination
	contamination_updated.emit(contamination_level, max_contamination)
	dungeon_exited.emit()

func trigger_contamination_damage() -> void:
	if PlayerManager.player:
		PlayerManager.player.take_contamination_damage()

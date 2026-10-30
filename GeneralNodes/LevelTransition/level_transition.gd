class_name LevelTransition extends Area2D

@export_file("*.tscn") var target_level: String
@export var target_spawn_name: String = ""
@export var next_level_music: AudioStream

@export_category("Dungeon Settings")
@export var is_dungeon_entrance: bool = false
@export var is_dungeon_exit: bool = false
@export var dungeon_zone_level: int = 1

@export_subgroup("Main Entrance")
@export var is_main_entrance: bool = false
@export_file("*.tscn") var custom_return_level: String = ""
@export var custom_return_spawn_name: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_trigger_transition.call_deferred()

func _trigger_transition() -> void:
	if target_level == "":
		print_debug("[LevelTransition] Brak przypisanej docelowej sceny!")
		return
		
	if is_dungeon_entrance:
		if is_main_entrance:
			DungeonManager.enter_dungeon(
				dungeon_zone_level, 
				custom_return_level, 
				custom_return_spawn_name, 
				next_level_music
			)
			print("[LevelTransition] Główne wejście (Główne!). Zapisano powrót do: ", custom_return_level, " | Spawn: ", custom_return_spawn_name)
		else:
			DungeonManager.enter_dungeon(dungeon_zone_level, "", "", next_level_music)
			print("[LevelTransition] Wejście boczne do dungeonu (zachowano poprzedni punkt powrotu).")
		
	elif is_dungeon_exit:
		DungeonManager.exit_dungeon()
		print("[LevelTransition] Wyjście z dungeonu – wyłączono skażenie.")
	else:
		if DungeonManager.is_in_dungeon:
			DungeonManager.enter_dungeon(dungeon_zone_level)
			print("[LevelTransition] Zmiana planszy wewnątrz dungeonu.")
	
	LevelManager.load_new_level(target_level, target_spawn_name, next_level_music)

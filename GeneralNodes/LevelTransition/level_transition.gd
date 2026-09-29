class_name LevelTransition extends Area2D

@export_file("*.tscn") var target_level: String
@export var target_spawn_name: String = ""
@export var next_level_music: AudioStream

@export_category("Audio Settings")
@export var keep_current_music: bool = false

@export_category("Dungeon Settings")
@export var is_dungeon_entrance: bool = false
@export var is_dungeon_exit: bool = false
@export var new_contamination_rate: float = 10.0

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
		DungeonManager.enter_dungeon(new_contamination_rate)
		print("[LevelTransition] Wejście do dungeonu – włączono skażenie.")
	elif is_dungeon_exit:
		DungeonManager.exit_dungeon()
		print("[LevelTransition] Wyjście z dungeonu – wyłączono skażenie.")
	else:
		if DungeonManager.is_in_dungeon:
			DungeonManager.exit_dungeon()
			print("[LevelTransition] Przejście do normalnej sceny – automatycznie wyłączono skażenie.")
	
	LevelManager.load_new_level(target_level, target_spawn_name, next_level_music)

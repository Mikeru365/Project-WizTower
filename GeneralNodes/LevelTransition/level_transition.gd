class_name LevelTransition extends Area2D

@export_file("*.tscn") var target_level: String
@export var target_spawn_name: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_trigger_transition.call_deferred()

func _trigger_transition() -> void:
	if target_level == "":
		print_debug("[LevelTransition] Brak przypisanej docelowej sceny!")
		return
		
	LevelManager.load_new_level(target_level, target_spawn_name)

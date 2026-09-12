class_name EnemyStateRetreat extends EnemyState

@export var anim_name : String = "walk"
@export var retreat_speed : float = 45.0

@export_category("AI")
@export var state_duration_min : float = 0.5 # Minimalny czas wycofywania
@export var state_duration_max : float = 1.0 # Maksymalny czas wycofywania
@export var next_state : EnemyState

var _timer : float = 0.0

func Enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	_timer -= _delta
	
	if _timer <= 0:
		return next_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	var dir_to_player = enemy.global_position.direction_to(enemy.player.global_position)
	var retreat_dir = dir_to_player * -1.0
		
	enemy.velocity = retreat_dir * retreat_speed
	enemy.direction = retreat_dir
	enemy.SetDirection(retreat_dir)
		
	return null

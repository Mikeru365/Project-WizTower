class_name BossStateRetreat extends EnemyState

@export var anim_name : String = "walk"
@export var retreat_speed : float = 45.0

@export_category("AI")
@export var state_duration_min : float = 1.0
@export var state_duration_max : float = 1.5
@export var next_state : EnemyState

var _timer : float = 0.0

func init() -> void:
	pass

func Enter() -> void:
	enemy.invulnerable = true
	_timer = randf_range(state_duration_min, state_duration_max)
	enemy.UpdateAnimation(anim_name)
	
func Exit() -> void:
	enemy.invulnerable = false

func Process(_delta: float) -> EnemyState:
	_timer -= _delta
	
	if _timer <= 0:
		return next_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	if enemy.player:
		var dir_to_player = enemy.global_position.direction_to(enemy.player.global_position)
		var retreat_dir = dir_to_player * -1.0
			
		enemy.velocity = retreat_dir * retreat_speed
			
	return null

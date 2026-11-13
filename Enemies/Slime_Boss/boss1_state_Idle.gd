class_name BossStateIdle extends EnemyState

@export var anim_name : String = "idle"

@export_category("AI")
@export var state_duration_min : float = 0.2
@export var state_duration_max : float = 0.6 
@export var after_idle_state : EnemyState
@export var chase_state : EnemyState
@export var vision_range : float = 250.0

var _timer : float = 0.0

func init() -> void:
	pass

func Enter() -> void:
	enemy.velocity = Vector2.ZERO
	_timer = randf_range(state_duration_min, state_duration_max)
	enemy.UpdateAnimation(anim_name)
	
func Exit() -> void:
	pass
	
func Process(_delta : float) -> EnemyState:
	if enemy.player and chase_state:
		var distance = enemy.global_position.distance_to(enemy.player.global_position)
		if distance <= vision_range:
			return chase_state
			
	_timer -= _delta
	if _timer <= 0:
		return after_idle_state
	return null
	
func Physics(_delta : float) -> EnemyState:
	return null

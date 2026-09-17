class_name SkeletonStateIdle extends EnemyState

@export var anim_name : String = "idle"

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5
@export var after_idle_state : EnemyState
@export var chase_state : EnemyState
@export var vision_range : float = 80.0

var _timer : float = 0.0

##What happens when we initialize this state.
func init() -> void:
	pass

## What happens when player enters this state
func Enter() -> void:
	enemy.velocity = Vector2.ZERO
	_timer = randf_range( state_duration_min, state_duration_max)
	enemy.UpdateAnimation( anim_name )
	pass
	
## What happens when player exit this state
func Exit() -> void:
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> EnemyState:
	if enemy.player and chase_state:
		var distance = enemy.global_position.distance_to(enemy.player.global_position)
		if distance <= vision_range:
			return chase_state
			
	_timer -= _delta
	if _timer <= 0:
		return after_idle_state
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> EnemyState:
	return null

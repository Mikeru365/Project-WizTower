class_name SkeletonStateWander extends EnemyState

@export var anim_name : String = "walk"
@export var wander_speed : float = 20.0

@export_category("AI")
@export var state_animation_duration : float = 0.6
@export var state_cycles_min : int =  1
@export var state_cycles_max : int =  3
@export var next_state : EnemyState
@export var chase_state : EnemyState
@export var vision_range : float = 80.0

var _timer : float = 0.0
var _direction : Vector2

##What happens when we initialize this state.
func init() -> void:
	pass

## What happens when player enters this state
func Enter() -> void:
	_timer = randi_range( state_cycles_min, state_cycles_max ) * state_animation_duration
	var rand = randi_range( 0, 3 )
	_direction = enemy.DIR_4[ rand ]
	enemy.direction = _direction
	enemy.velocity = _direction * wander_speed
	enemy.SetDirection( _direction )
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
		return next_state
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> EnemyState:
	return null

extends EnemyState
class_name SkeletonStateWander

@export var anim_name : String = "walk"
@export var wander_speed : float = 20.0

@export_category("AI")
@export var state_duration_min : float = 1.0
@export var state_duration_max : float = 2.5
@export var next_state : EnemyState
@export var chase_state : EnemyState
@export var vision_range : float = 80.0

var _timer : float = 0.0
var _direction : Vector2

func init() -> void:
	pass

func Enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)
	
	var random_angle = randf_range(0, TAU)
	_direction = Vector2.RIGHT.rotated(random_angle).normalized()
	
	enemy.direction = _direction
	
	var anim_dir = Vector2.ZERO
	if abs(_direction.x) > abs(_direction.y):
		anim_dir = Vector2.RIGHT if _direction.x > 0 else Vector2.LEFT
	else:
		anim_dir = Vector2.DOWN if _direction.y > 0 else Vector2.UP

	enemy.SetDirection(anim_dir)
	enemy.UpdateAnimation(anim_name)

func Exit() -> void:
	pass

func Process(_delta: float) -> EnemyState:
	if enemy.player and chase_state:
		var distance = enemy.global_position.distance_to(enemy.player.global_position)
		if distance <= vision_range:
			return chase_state
			
	_timer -= _delta
	if _timer <= 0:
		return next_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	enemy.velocity = _direction * wander_speed
	return null

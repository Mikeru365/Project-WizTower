class_name BossStateWander extends EnemyState

@export var anim_name : String = "walk"
@export var wander_speed : float = 25.0 

@export_category("AI")
@export var state_animation_duration : float = 0.8 
@export var state_cycles_min : int = 1
@export var state_cycles_max : int = 2 
@export var next_state : EnemyState 
@export var chase_state : EnemyState 
@export var vision_range : float = 250.0 

var _timer : float = 0.0
var _direction : Vector2

func init() -> void:
	pass

func Enter() -> void:
	_timer = randi_range(state_cycles_min, state_cycles_max) * state_animation_duration
	
	var random_angle = randf_range(0, PI * 2.0)
	_direction = Vector2(cos(random_angle), sin(random_angle))
	
	enemy.velocity = _direction * wander_speed
	enemy.UpdateAnimation(anim_name)

	if _direction.x != 0:
		pass
	
func Exit() -> void:
	pass
	
func Process(_delta : float) -> EnemyState:
	if enemy.player and chase_state:
		var distance = enemy.global_position.distance_to(enemy.player.global_position)
		if distance <= vision_range:
			return chase_state
			
	_timer -= _delta
	if _timer <= 0:
		return next_state
		
	return null
	
func Physics(_delta : float) -> EnemyState:
	return null

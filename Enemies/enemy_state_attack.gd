class_name EnemyStateAttack extends EnemyState

@export var anim_name : String = "walk"
@export var dash_speed : float = 150.0
@export var decelerate_speed : float = 5.0

@export_category("AI")
@export var attack_duration : float = 0.6
@export var next_state : EnemyState

var _timer : float = 0.0
var _direction : Vector2

func Enter() -> void:
	_timer = attack_duration
	
	if enemy.player:
		_direction = enemy.global_position.direction_to(enemy.player.global_position)
	else:
		_direction = enemy.direction
		
	enemy.direction = _direction
	enemy.SetDirection(_direction)
	enemy.velocity = _direction * dash_speed
	
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	_timer -= _delta
	
	enemy.velocity -= enemy.velocity * decelerate_speed * _delta
	
	if _timer <= 0:
		return next_state
		
	return null

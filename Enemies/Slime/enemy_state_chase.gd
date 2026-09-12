class_name EnemyStateChase extends EnemyState

@export var anim_name : String = "walk"
@export var chase_speed : float = 40.0

@export_category("AI")
@export var vision_range : float = 100.0
@export var attack_range : float = 30.0
@export var lost_state : EnemyState
@export var attack_state : EnemyState

func Enter() -> void:
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	if not enemy.player:
		return lost_state
		
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	if distance > vision_range:
		return lost_state
	if distance <= attack_range:
		return attack_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	var dir = enemy.global_position.direction_to(enemy.player.global_position)
	
	enemy.velocity = dir * chase_speed
	enemy.direction = dir
	enemy.SetDirection(dir)
		
	return null

class_name SkeletonStateChase extends EnemyState

@export var anim_name : String = "walk"
@export var chase_speed : float = 40.0

@export_category("AI")
@export var vision_range : float = 100.0
@export var attack_range : float = 30.0
@export var lost_state : EnemyState
#@export var attack_state : EnemyState

func Enter() -> void:
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	if not enemy.player:
		return lost_state
		
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	if distance > vision_range:
		return lost_state
	#if distance <= attack_range:
	#	return attack_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	var dir = enemy.global_position.direction_to(enemy.player.global_position)
	
	enemy.velocity = dir * chase_speed
	
	var anim_dir = Vector2.ZERO
	if abs(dir.x) > abs(dir.y):
		anim_dir = Vector2.RIGHT if dir.x > 0 else Vector2.LEFT
	else:
		anim_dir = Vector2.DOWN if dir.y > 0 else Vector2.UP
		
	enemy.direction = anim_dir
	enemy.SetDirection(anim_dir)
	enemy.UpdateAnimation(anim_name)
		
	return null

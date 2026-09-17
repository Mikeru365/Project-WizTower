class_name SkeletonStateRangedChase extends EnemyState

@export var anim_name : String = "walk"
@export var chase_speed : float = 40.0
@export var retreat_speed : float = 55.0

@export_category("AI")
@export var vision_range : float = 200.0
@export var shoot_range_max : float = 120.0
@export var shoot_range_min : float = 70.0
@export var raycast_length : float = 20.0

@export var lost_state : EnemyState
@export var shoot_state : EnemyState

@onready var wall_check: RayCast2D = $"../../WallCheckRayCast"

func Enter() -> void:
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	if not enemy.player:
		return lost_state
		
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	var dir_to_player = enemy.global_position.direction_to(enemy.player.global_position)
	
	if distance > vision_range:
		return lost_state
		
	if distance < shoot_range_min:
		wall_check.target_position = -dir_to_player * raycast_length
		wall_check.force_raycast_update()
		
		if wall_check.is_colliding():
			return shoot_state
			
	elif distance <= shoot_range_max and distance >= shoot_range_min:
		return shoot_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	var dir = enemy.global_position.direction_to(enemy.player.global_position)
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	
	var actual_move_direction : Vector2
	
	if distance < shoot_range_min:
		actual_move_direction = -dir
		enemy.velocity = actual_move_direction * retreat_speed
	else:
		actual_move_direction = dir
		enemy.velocity = actual_move_direction * chase_speed
	
	var anim_dir = Vector2.ZERO
	if abs(actual_move_direction.x) > abs(actual_move_direction.y):
		anim_dir = Vector2.RIGHT if actual_move_direction.x > 0 else Vector2.LEFT
	else:
		anim_dir = Vector2.DOWN if actual_move_direction.y > 0 else Vector2.UP
		
	enemy.direction = anim_dir
	enemy.SetDirection(anim_dir)
	enemy.UpdateAnimation(anim_name)
		
	return null

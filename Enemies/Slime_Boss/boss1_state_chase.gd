class_name BossStateChase extends EnemyState

@export var anim_name : String = "walk" 
@export var chase_speed : float = 60.0 

@export_category("AI")
@export var vision_range : float = 350.0 
@export var lost_state : EnemyState

func Enter() -> void:
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	if not enemy.player:
		return lost_state
		
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	
	if distance > vision_range:
		return lost_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	if not enemy.player:
		return null
		
	var dir = enemy.global_position.direction_to(enemy.player.global_position)
	
	enemy.velocity = dir * chase_speed
	
	if dir.x != 0:
		enemy.sprite.scale.x = -1 if dir.x < 0 else 1
		
	return null

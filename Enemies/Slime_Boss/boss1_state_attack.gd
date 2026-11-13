class_name BossStateAttack extends EnemyState

@export var anim_name : String = "attack"
@export var attack_duration : float = 0.8

@export_category("AI")
@export var next_state : EnemyState

var _timer : float = 0.0

func init() -> void:
	pass

func Enter() -> void:
	enemy.velocity = Vector2.ZERO
	
	if enemy.player:
		var dir_to_player = enemy.global_position.direction_to(enemy.player.global_position)
		if dir_to_player.x != 0:
			pass
	
	enemy.UpdateAnimation(anim_name)
	
	_timer = attack_duration
	
func Exit() -> void:
	pass
	
func Process(_delta : float) -> EnemyState:
	_timer -= _delta
	
	if _timer <= 0:
		return next_state
		
	return null
	
func Physics(_delta : float) -> EnemyState:
	return null

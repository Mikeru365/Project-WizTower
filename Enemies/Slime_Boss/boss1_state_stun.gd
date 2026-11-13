class_name BossStateStun extends EnemyState

@export var anim_name : String = "stun"
@export var knockback_speed : float = 100.0 
@export var decelerate_speed : float = 10.0

@export_category("AI")
@export var next_state : EnemyState
@export var retreat_state : EnemyState
@export_range(0.0, 1.0) var retreat_chance : float = 0.3

var _damage_position : Vector2
var _direction : Vector2
var _animation_finished : bool = false

func init() -> void:
	enemy.EnemyDamaged.connect(_on_enemy_damaged)

func Enter() -> void:
	enemy.invulnerable = true
	_animation_finished = false
	
	_direction = enemy.global_position.direction_to(_damage_position)
	enemy.velocity = _direction * -knockback_speed
	
	enemy.UpdateAnimation(anim_name)
	enemy.animation_player.animation_finished.connect(_on_animation_finished)
	
func Exit() -> void:
	enemy.invulnerable = false
	enemy.animation_player.animation_finished.disconnect(_on_animation_finished)
	
func Process(_delta : float) -> EnemyState:
	if _animation_finished:
		if retreat_state and randf() <= retreat_chance:
			return retreat_state
		return next_state
		
	enemy.velocity -= enemy.velocity * decelerate_speed * _delta
	return null
	
func Physics(_delta : float) -> EnemyState:
	return null
	
func _on_enemy_damaged(hurt_box : HurtBox) -> void:
	_damage_position = hurt_box.global_position
	state_machine.ChangeState(self)
	
func _on_animation_finished(_a : String) -> void:
	_animation_finished = true

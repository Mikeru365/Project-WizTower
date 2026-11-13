class_name BossStateDestroy extends EnemyState

@export var anim_name : String = "destroy"
@export var knockback_speed : float = 100.0
@export var decelerate_speed : float = 10.0

@export_category("AI")

var _damage_position : Vector2
var _direction : Vector2

func init() -> void:
	enemy.EnemyDestroyed.connect(_on_enemy_destroyed)

func Enter() -> void:
	enemy.invulnerable = true
	_direction = enemy.global_position.direction_to(_damage_position)
	enemy.velocity = _direction * -knockback_speed
	enemy.UpdateAnimation(anim_name)
	enemy.animation_player.animation_finished.connect(_on_animation_finished)
	
func Exit() -> void:
	pass
	
func Process(_delta : float) -> EnemyState:
	enemy.velocity -= enemy.velocity * decelerate_speed * _delta
	return null
	
func Physics(_delta : float) -> EnemyState:
	return null
	
func _on_enemy_destroyed(hurt_box : HurtBox) -> void:
	_damage_position = hurt_box.global_position
	state_machine.ChangeState(self)
	
func _on_animation_finished(_a : String) -> void:
	enemy.queue_free()

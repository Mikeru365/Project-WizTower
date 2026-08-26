class_name EnemyStateDestory extends EnemyState

@export var anim_name : String = "destroy"
@export var knocback_speed : float = 200.0
@export var decelerate_speed : float = 10.0

@export_category("AI")

var _damage_position : Vector2
var _direction : Vector2

##What happens when we initialize this state.
func init() -> void:
	enemy.EnemyDestroyed.connect( _on_enemy_destroyed )
	pass

## What happens when player enters this state
func Enter() -> void:
	enemy.invulnerable = true
	
	enemy.drop_items.call_deferred()
	
	_direction =  enemy.global_position.direction_to( _damage_position )
	enemy.direction = _direction
	enemy.SetDirection( _direction )
	enemy.velocity = _direction * - knocback_speed
	enemy.animation_player.play( "destroy" )
	enemy.animation_player.animation_finished.connect( _on_animation_finished)
	pass
	
## What happens when player exit this state
func Exit() -> void:
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> EnemyState:
	enemy.velocity -= enemy.velocity * decelerate_speed * _delta
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> EnemyState:
	return null
	
func _on_enemy_destroyed(hurt_box : HurtBox) -> void:
	_damage_position = hurt_box.global_position
	state_machine.ChangeState( self )
	
func _on_animation_finished( _a : String ) -> void:
	enemy.queue_free()

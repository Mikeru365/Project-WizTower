class_name State_Stun extends State

@export var knocback_speed : float = 50.0
@export var decelerate_speed : float = 10.0
@export var invulnerable_duration : float = 1.0

const PDAMAGED_SFX = preload("res://SFX/Player/fish 14.wav")

var hurt_box : HurtBox
var direction : Vector2


@onready var idle: State = $"../Idle"

var next_state : State = null

func init() -> void:
	player.PlayerDamaged.connect( _player_damaged)

## What happens when player enters this state
func Enter() -> void:
	AudioManager.play_sfx(PDAMAGED_SFX)
	player.UpdateAnimation("stun")
	player.animation_player.animation_finished.connect( _animation_finished )
	
	direction = player.global_position.direction_to( hurt_box.global_position )
	var force : float = hurt_box.knockback_force if hurt_box.knockback_force > 0.0 else knocback_speed
	player.velocity = direction * -force
	
	player.make_invulnerable( invulnerable_duration )
	
	pass
	
## What happens when player exit this state
func Exit() -> void:
	next_state = null
	player.animation_player.animation_finished.disconnect( _animation_finished )
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> State:
	return next_state
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> State:
	return null
	
func _player_damaged( _hurt_box : HurtBox) -> void:
	hurt_box = _hurt_box
	state_machine.ChangeState( self )
	pass
	
func _animation_finished( _a : String ) -> void:
	next_state = idle
	

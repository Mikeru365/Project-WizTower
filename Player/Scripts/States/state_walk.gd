class_name State_Walk extends State

@export var move_speed : float = 100.0
@onready var idle: State = $"../Idle"
@onready var attack: State = $"../Attack"
@onready var dash: State = $"../Dash"
@onready var magic: State = $"../Magic"

## What happens when player enters this state
func Enter() -> void:
	player.UpdateAnimation("walk")
	pass
	
## What happens when player exit this state
func Exit() -> void:
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> State:
	if player.direction == Vector2.ZERO:
		return idle
		
	player.velocity = player.direction * move_speed
	
	if player.SetDirection():
		player.UpdateAnimation("walk")
		
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> State:
	return null
	
## What happens with input events in this state
func HandleInput( _event : InputEvent ) -> State:
	if _event.is_action_pressed("attack"):
		return attack
		
	if _event.is_action_pressed("casting"):
		return magic
	
	if _event.is_action_pressed("dash") and not dash.is_on_cooldown:
		return dash
		
	return null

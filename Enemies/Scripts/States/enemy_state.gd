class_name EnemyState extends Node

var enemy : Enemy
var state_machine : EnemyStateMachine

##What happens when we initialize this state.
func init() -> void:
	pass

## What happens when player enters this state
func Enter() -> void:
	pass
	
## What happens when player exit this state
func Exit() -> void:
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> EnemyState:
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> EnemyState:
	return null

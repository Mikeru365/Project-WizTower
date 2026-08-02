class_name PlayerStateMachine
extends Node

## Array storing all available states managed by this state machine.
var states : Array[ State ]
## Reference to the previously active state before the last transition.
var prev_state : State
## Reference to the currently active state being processed.
var current_state : State

## Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Disable processing initially until the state machine is properly initialized.
	process_mode = Node.PROCESS_MODE_DISABLED
	pass # Replace with function body.

## Called every frame, handling frame-by-frame updates and delegating them to the current state.
## [param delta]: The elapsed time since the previous frame.
func _process(delta: float) -> void:
	ChangeState( current_state.Process( delta ) )
	pass
	
## Called during physics ticks, handling physics calculations and delegating them to the current state.
## [param delta]: The elapsed time since the previous physics frame.
func _physics_process(delta: float) -> void:
	ChangeState( current_state.Physics( delta ) )
	pass
	
## Handles unhandled input events (such as key presses or actions) and delegates them to the current state.
## [param event]: The input event object.
func _unhandled_input(event: InputEvent) -> void:
	ChangeState( current_state.HandleInput( event ) )


## Initializes the state machine, links child state nodes to the player, and activates processing.
## [param _player]: The Player instance that these states will manipulate.
func Initialize( _player : Player) -> void:
	states = []
	
	for c in get_children():
		if c is State:
			states.append(c)
			
	if states.size() == 0:
		return
	
	states[0].player = _player
	states[0].state_machine = self
	
	for state in states:
		state.init()
	
	ChangeState(states[0])
	process_mode = Node.PROCESS_MODE_INHERIT


## Transitions the state machine from the current state to a new target state, calling exit and enter methods.
## [param new_state]: The target State to switch to.
func ChangeState( new_state : State) -> void:
	if new_state == null || new_state == current_state:
		return
		
	if current_state:
		current_state.Exit()
		
	prev_state = current_state
	current_state = new_state
	current_state.Enter()

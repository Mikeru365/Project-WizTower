class_name State_Dash extends State

var dashing : bool = false

@export var dash_distance : float = 48.0 
@export var dash_duration : float = 0.2
@export var cooldown : float = 0.2

@onready var walk: State = $"../Walk"
@onready var idle: State = $"../Idle"

var direction : Vector2 = Vector2.ZERO
var is_on_cooldown : bool = false

func init() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT

func Enter() -> void:
	player.UpdateAnimation("dash") 
	dashing = true
	
	if player.direction != Vector2.ZERO:
		direction = player.direction.normalized()
	else:
		direction = player.cardinal_direction
		
	var starting_position = player.global_position
	var target_position = starting_position + (direction * dash_distance)
	
	player.make_invulnerable(dash_duration)
	
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.tween_method(
		func(progress: float):
			var current_target = starting_position.lerp(target_position, progress)
			var motion = current_target - player.global_position
			player.move_and_collide(motion),
		0.0, 1.0, dash_duration
	)
	
	tween.tween_callback(EndDash)

func Exit() -> void:
	dashing = false
	player.velocity = Vector2.ZERO
	start_cooldown()

func Process( _delta : float ) -> State:
	if dashing == false:
		if player.direction == Vector2.ZERO:
			return idle
		else:
			return walk
	return null

func Physics( _delta : float ) -> State:
	player.velocity = Vector2.ZERO
	return null

func HandleInput( _event : InputEvent ) -> State:
	return null

func EndDash() -> void:
	dashing = false
	
func start_cooldown() -> void:
	is_on_cooldown = true
	await get_tree().create_timer(cooldown).timeout
	is_on_cooldown = false

class_name State_Death extends State

@onready var animation_player: AnimationPlayer = $"../../AnimationPlayer"

const GameState = GameManager.GameState

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.

func init() -> void:
	pass

## What happens when player enters this state
func Enter() -> void:
	player.invulnerable = true
	player.hit_box.monitoring = false
	player.velocity = Vector2.ZERO
	animation_player.play("death")
	animation_player.animation_finished.connect(_on_animation_finished)
	pass
	
## What happens when player exit this state
func Exit() -> void:
	player.animation_player.animation_finished.disconnect(_on_animation_finished)
	pass
	
## What happens during the _process in this state
func Process( _delta : float ) -> State:
	return null
	
## What happens during the _physics_process in this state
func Physics( _delta : float ) -> State:
	player.velocity = Vector2.ZERO
	return null
	
func _on_animation_finished( anim_name : String ) -> void:
	if anim_name == "death":
		GameManager.change_state(GameState.GAME_OVER)

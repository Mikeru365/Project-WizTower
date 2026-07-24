class_name Player extends CharacterBody2D

signal DirectionChanged( new_direction : Vector2)
signal PlayerDamaged( hurt_box : HurtBox )
signal HealthChanged

var cardinal_direction : Vector2 = Vector2.DOWN
const DIR_4 = [ Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP ]
var direction : Vector2 = Vector2.ZERO

var invulnerable : bool = false
var hp : int = 2
var max_hp : int = 6


@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var state_machine: PlayerStateMachine = $StateMachine
@onready var hit_box: HitBox = $HitBox


func _ready() -> void:
	PlayerManager.player = self
	state_machine.Initialize(self)
	hit_box.Damaged.connect( _take_damage )
	pass
	
func _process(delta: float) -> void:
	#direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	#direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	direction = Vector2(
		Input.get_axis("left","right"),
		Input.get_axis("up","down")	
	).normalized()
	pass

func _physics_process(delta: float) -> void:
	
	move_and_slide()
	
	pass
	
func SetDirection() -> bool:
	if direction == Vector2.ZERO:
		return false

	#var direction_id : int = int( round( (direction + cardianl_direction * 0.1).angle() / TAU * DIR_4.size() ) )
	var direction_id : int = int( round( (direction).angle() / TAU * DIR_4.size() ) )
	var new_dir = DIR_4[ direction_id ]
	if new_dir == cardinal_direction:
		return false
		
	cardinal_direction = new_dir
	DirectionChanged.emit( new_dir )
	sprite.scale.x = -1 if cardinal_direction == Vector2.RIGHT else 1
	return true
		
func UpdateAnimation( state : String ) -> void:
	animation_player.play(state + "_" + AnimDirection())	
	pass

func AnimDirection() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"
		
func _take_damage( hurt_box : HurtBox ) -> void:
	if invulnerable:
		return
	if hp > 0:
		hp = clamp(hp - hurt_box.damage, 0, max_hp)
		PlayerDamaged.emit( hurt_box )
		HealthChanged.emit()
	elif hp == 0:
		state_machine.ChangeState(state_machine.get_node("Death"))

func update_hp( amount : int ) -> void:
	hp = clamp(hp + amount, 0, max_hp)
	HealthChanged.emit()
	
func increase_max_hp( amount : int = 2 ) -> void:
	max_hp += amount
	hp += amount
	HealthChanged.emit()

func make_invulnerable( _duration : float = 1.0 ) -> void:
	invulnerable = true
	hit_box.monitoring = false
	
	await get_tree().create_timer( _duration ).timeout
	
	invulnerable = false
	hit_box.monitoring = true
	
	pass
	
	
	

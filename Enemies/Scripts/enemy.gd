class_name Enemy extends CharacterBody2D

signal DirectionChanged( new_direction : Vector2)
signal EnemyDamaged( hurt_box : HurtBox )
signal EnemyDestroyed( hurt_box : HurtBox )

const DIR_4 = [ Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP ]
const DAMAGED_SFX = preload("res://SFX/Enemies/fish 9.wav")
@export_category("Drop")
@export var drops: Array[EnemyDropData] = []
@export var item_pickup_scene: PackedScene = preload("res://GeneralNodes/PickupArea/PickupArea.tscn")

@export var hp : int = 3

var cardinal_direction : Vector2 = Vector2.DOWN
var direction :Vector2 = Vector2.ZERO
var player : Player
var invulnerable : bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var hit_box: HitBox = $HitBox
@onready var state_machine: EnemyStateMachine = $EnemyStateMachine


func _ready() -> void:
	state_machine.initialize( self )
	player = PlayerManager.player
	hit_box.Damaged.connect( _take_damage )
	pass
	
	
func _process(delta: float) -> void:
	pass
	
	
func _physics_process(delta: float) -> void:
	move_and_slide()
	pass
	
	
func SetDirection( _new_direction : Vector2 ) -> bool:
	if direction == Vector2.ZERO:
		return false

	var direction_id : int = int( round( (direction).angle() / TAU * DIR_4.size() ) )
	var new_dir = DIR_4[ direction_id ]
	if new_dir == cardinal_direction:
		return false
		
	cardinal_direction = new_dir
	DirectionChanged.emit( new_dir )
	sprite.scale.x = -1 if cardinal_direction == Vector2.LEFT else 1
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
	if invulnerable == true:
		return
	hp -= hurt_box.damage
	if hp > 0:
		AudioManager.play_sfx(DAMAGED_SFX)
		EnemyDamaged.emit( hurt_box )
	else:
		EnemyDestroyed.emit( hurt_box )
		
func drop_items() -> void:
	if drops.is_empty() or not item_pickup_scene:
		return
		
	var current_scene = get_tree().current_scene
	if not current_scene:
		return
	
	for drop_data in drops:
		if not drop_data or not drop_data.item:
			continue
			
		if randf() > drop_data.drop_chance:
			continue
			
		var drop_count = randi_range(drop_data.min_count, drop_data.max_count)
		
		for i in range(drop_count):
			var pickup = item_pickup_scene.instantiate()
			var random_offset = Vector2(randf_range(-15, 15), randf_range(-15, 15))
			pickup.global_position = global_position + random_offset
			
			pickup.item = drop_data.item
			pickup.count = 1
			current_scene.add_child(pickup)
	

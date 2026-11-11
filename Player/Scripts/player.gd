class_name Player extends CharacterBody2D

signal DirectionChanged( new_direction : Vector2)
signal PlayerDamaged( hurt_box : HurtBox )
signal HealthChanged
signal ManaChanged

@export var inv: Inventory

var invulnerable : bool = false
var hp : int = 6
var max_hp : int = 6
var max_mana: int = 10
var mana: int = 10
var can_move: bool = true

var direction : Vector2 = Vector2.ZERO
var cardinal_direction : Vector2 = Vector2.DOWN
const DIR_4 = [ Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP ]

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var state_machine: PlayerStateMachine = $StateMachine
@onready var hit_box: HitBox = $HitBox


func _ready() -> void:
	PlayerManager.set_player(self)
	
	state_machine.Initialize(self)
	hit_box.Damaged.connect(_take_damage)
	await get_tree().process_frame
	
	if PlayerManager.has_loaded_position:
		global_position = PlayerManager.loaded_position
		PlayerManager.has_loaded_position = false
		print("[Player] Przywrócono pozycję z pliku zapisu: ", global_position)
	else:
		_teleport_to_spawn_point()
	
func _process(delta: float) -> void:
	#direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	#direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	if not can_move:
		direction = Vector2.ZERO
		return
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
	#sprite.scale.x = -1 if cardinal_direction == Vector2.RIGHT else 1
	return true
		
func UpdateAnimation( state : String ) -> void:
	animation_player.play(state + "_" + AnimDirection())	
	pass

func AnimDirection() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	elif cardinal_direction == Vector2.RIGHT:
		return "right"
	elif cardinal_direction == Vector2.LEFT:
		return "left"
	else:
		return "down"
		
func _take_damage(hurt_box: HurtBox) -> void:
	if invulnerable:
		return
	if hp > 0:
		hp = clamp(hp - hurt_box.damage, 0, max_hp)
		PlayerManager.hp = hp
		PlayerDamaged.emit(hurt_box)
		HealthChanged.emit()
		PlayerManager.player_health_changed.emit()

	if hp <= 0:
		state_machine.ChangeState(state_machine.get_node("Death"))

func update_hp(amount: int) -> void:
	hp = clamp(hp + amount, 0, max_hp)
	PlayerManager.hp = hp
	HealthChanged.emit()
	PlayerManager.player_health_changed.emit()
	
func increase_max_hp( amount : int = 1 ) -> void:
	max_hp += amount
	hp = max_hp
	PlayerManager.max_hp = max_hp
	PlayerManager.hp = hp
	HealthChanged.emit()
	PlayerManager.player_health_changed.emit()

func make_invulnerable( _duration : float = 1.0 ) -> void:
	invulnerable = true
	hit_box.monitoring = false
	
	await get_tree().create_timer( _duration ).timeout
	
	invulnerable = false
	hit_box.monitoring = true
	
	pass
	
func _teleport_to_spawn_point() -> void:
	var spawn_name = LevelManager.target_spawn_name
	
	if spawn_name == "":
		spawn_name = "PlayerSpawn"
		
	var current_scene = get_tree().current_scene
	if not current_scene:
		return

	var spawn_node = current_scene.find_child(spawn_name, true, false)
	
	if spawn_node is Marker2D or spawn_node is Node2D:
		global_position = spawn_node.global_position
		print("[Player] Przeteleportowano do punktu: ", spawn_name, " na pozycji: ", global_position)
	else:
		print("[Player] Ostrzeżenie: Nie znaleziono punktu spawnu: '", spawn_name, "'. Gracz pozostaje na pozycji domyślnej.")
		
	LevelManager.target_spawn_name = ""
	
func take_contamination_damage() -> void:
	var is_contamination_max = DungeonManager.contamination_level >= DungeonManager.max_contamination
	
	if is_contamination_max and hp <= 1:
		hp = 1
		print("[Player] Osiągnięto maksymalne skażenie przy 1 HP – ewakuacja do jaskini!")
		teleport_to_cave_entrance()
	else:
		update_hp(-1)
		print("[Player] Skażenie zadało obrażenia! Aktualne HP: ", hp)

func teleport_to_cave_entrance() -> void:
	DungeonManager.exit_dungeon()
	
	var target_scene = DungeonManager.return_scene_path
	var spawn_name = DungeonManager.return_spawn_name
	var music = DungeonManager.return_music
	
	if target_scene == "":
		target_scene = "res://Playground.tscn"
	if spawn_name == "":
		spawn_name = "SpawnFromCave"
		
	print("[Player] Ewakuacja z dungeonu do: ", target_scene, " na spawn: ", spawn_name)
	
	LevelManager.target_spawn_name = spawn_name
	LevelManager.load_new_level(target_scene, spawn_name, music)
	
func consume_mana(amount: int) -> bool:
	if mana >= amount:
		mana -= amount
		ManaChanged.emit()
		return true
	return false
	
func take_poison_damage() -> void:
	var is_contamination_max = DungeonManager.contamination_level >= DungeonManager.max_contamination
	
	if is_contamination_max and hp <= 1:
		hp = 1
		teleport_to_cave_entrance()
	else:
		hp = clamp(hp - 1, 0, max_hp)
		PlayerManager.hp = hp
		HealthChanged.emit()
		PlayerManager.player_health_changed.emit()

		if hp <= 0:
			state_machine.ChangeState(state_machine.get_node("Death"))

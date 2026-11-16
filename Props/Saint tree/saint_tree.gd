class_name Saint_Tree extends Node2D

@export var item_to_drop: Item
@export var min_drop_count: int = 10
@export var max_drop_count: int = 20

const BREAK_SFX = preload("res://SFX/Props/wood break 1.wav")

@export var item_pickup_scene: PackedScene = preload("res://GeneralNodes/PickupArea/PickupArea.tscn")
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	$HitBox.Damaged.connect(TakeDamage)

func TakeDamage(_hurtbox: HurtBox) -> void:
	AudioManager.play_sfx(BREAK_SFX)
	$HitBox.set_deferred("monitoring", false)
	call_deferred("_execute_damage_sequence")

func _execute_damage_sequence() -> void:
	drop_items()
	animation_player.play("Destroy")
	await get_tree().create_timer(0.3).timeout
	
	queue_free()

func drop_items() -> void:
	if not item_to_drop or not item_pickup_scene:
		return
		
	var drop_count = randi_range(min_drop_count, max_drop_count)
	
	var current_scene = get_tree().current_scene
	if not current_scene:
		return
	
	for i in range(drop_count):
		var pickup = item_pickup_scene.instantiate()
		var random_offset = Vector2(randf_range(-25, 25), randf_range(-25, 25))
		pickup.global_position = global_position + random_offset
		pickup.item = item_to_drop
		pickup.count = 1
		current_scene.add_child(pickup)

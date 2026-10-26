extends Node2D

@export_category("Saw setup")
@export var tile_size: int = 16
@export var travel_tiles: int = 3
@export var travel_time: float = 1.0
@export var wait_duration: float = 1.5
@export var start_delay: float = 0.0
@export var resting_frame: int = 0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurt_box: HurtBox = $HurtBox
@onready var collision_shape: CollisionShape2D = $HurtBox/CollisionShape2D
@onready var timer: Timer = $Timer
@onready var sprite_2d: Sprite2D = $Sprite2D

var is_moving_right: bool = true
var player_in_range: HitBox = null
var damage_timer: Timer
var tween: Tween
var base_x: float = 0.0

func _ready() -> void:
	base_x = position.x
	timer.one_shot = true

	damage_timer = Timer.new()
	damage_timer.wait_time = 0.5
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	add_child(damage_timer)

	hurt_box.area_entered.connect(_on_hurt_box_area_entered)
	hurt_box.area_exited.connect(_on_hurt_box_area_exited)

	sprite_2d.frame = resting_frame
	_set_danger_state(false)
	
	if start_delay > 0.0:
		await get_tree().create_timer(start_delay).timeout
	
	timer.timeout.connect(_on_timer_timeout)
	_start_movement_cycle()

func _start_movement_cycle() -> void:
	timer.stop()
	
	var distance_pixels = travel_tiles * tile_size
	
	var target_x: float
	if is_moving_right:
		target_x = base_x + distance_pixels
	else:
		target_x = base_x
	
	if is_moving_right:
		animation_player.play("spin_right")
	else:
		animation_player.play("spin_left")
		
	_set_danger_state(true)
	if tween and tween.is_valid():
		tween.kill()
		
	tween = create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", target_x, travel_time)
	
	await tween.finished
	
	_set_danger_state(false)
	animation_player.stop()
	sprite_2d.frame = resting_frame

	timer.wait_time = wait_duration
	timer.start()

func _on_timer_timeout() -> void:
	is_moving_right = !is_moving_right
	_start_movement_cycle()

func _set_danger_state(dangerous: bool) -> void:
	if dangerous:
		collision_shape.set_deferred("disabled", false)
		hurt_box.monitoring = true
		_check_overlapping_player()
	else:
		hurt_box.monitoring = false
		collision_shape.set_deferred("disabled", true)
		damage_timer.stop()
		player_in_range = null

func _on_hurt_box_area_entered(area: Area2D) -> void:
	player_in_range = area
	if hurt_box.monitoring:
		_deal_damage()
		damage_timer.start()

func _on_hurt_box_area_exited(area: Area2D) -> void:
	if area == player_in_range:
		player_in_range = null
		damage_timer.stop()

func _on_damage_timer_timeout() -> void:
	if hurt_box.monitoring and player_in_range != null:
		_deal_damage()
	else:
		damage_timer.stop()

func _deal_damage() -> void:
	if player_in_range:
		player_in_range.TakeDamage(hurt_box)

func _check_overlapping_player() -> void:
	var overlapping = hurt_box.get_overlapping_areas()
	for area in overlapping:
		if area is HitBox:
			player_in_range = area
			_deal_damage()
			damage_timer.start()
			break

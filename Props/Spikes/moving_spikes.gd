extends Node2D

@export var start_delay: float = 0.0
@export var active_duration: float = 1.5
@export var inactive_duration: float = 1.5

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurt_box: HurtBox = $HurtBox
@onready var collision_shape: CollisionShape2D = $HurtBox/CollisionShape2D
@onready var timer: Timer = $Timer

var is_dangerous: bool = false
var player_in_range: HitBox = null
var damage_timer: Timer

func _ready() -> void:
	damage_timer = Timer.new()
	damage_timer.wait_time = 0.5
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	add_child(damage_timer)

	hurt_box.area_entered.connect(_on_hurt_box_area_entered)
	hurt_box.area_exited.connect(_on_hurt_box_area_exited)

	hurt_box.monitoring = false
	collision_shape.disabled = true
	
	if start_delay > 0.0:
		await get_tree().create_timer(start_delay).timeout
	
	_start_next_phase(true)
	timer.timeout.connect(_on_timer_timeout)

func _start_next_phase(going_to_be_dangerous: bool) -> void:
	is_dangerous = going_to_be_dangerous
	
	if is_dangerous:
		animation_player.play("spikes_move")
		collision_shape.set_deferred("disabled", false)
		hurt_box.monitoring = true
		timer.wait_time = active_duration
		_check_overlapping_player()
	else:
		animation_player.play_backwards("spikes_move")
		hurt_box.monitoring = false
		collision_shape.set_deferred("disabled", true)
		damage_timer.stop()
		player_in_range = null
		timer.wait_time = inactive_duration
		
	timer.start()

func _on_timer_timeout() -> void:
	_start_next_phase(!is_dangerous)

func _on_hurt_box_area_entered(area: Area2D) -> void:
	player_in_range = area
	if is_dangerous:
		_deal_damage()
		damage_timer.start()

func _on_hurt_box_area_exited(area: Area2D) -> void:
	if area == player_in_range:
		player_in_range = null
		damage_timer.stop()

func _on_damage_timer_timeout() -> void:
	if is_dangerous and player_in_range != null:
		_deal_damage()
	else:
		damage_timer.stop()

func _deal_damage() -> void:
	if player_in_range:
		player_in_range.TakeDamage(hurt_box)

func _check_overlapping_player() -> void:
	var overlapping = hurt_box.get_overlapping_areas()
	for area in overlapping:
		player_in_range = area
		_deal_damage()
		damage_timer.start()
		break

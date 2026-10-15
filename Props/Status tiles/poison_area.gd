class_name PoisonArea extends Area2D

@export var damage_interval: float = 2.0

@onready var timer: Timer = $Timer

var player_in_range: CharacterBody2D = null

func _ready() -> void:
	timer.wait_time = damage_interval
	timer.timeout.connect(_on_timer_timeout)
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_range = body
		_apply_damage()
		timer.start()

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null
		timer.stop()

func _on_timer_timeout() -> void:
	if player_in_range != null:
		_apply_damage()
	else:
		timer.stop()

func _apply_damage() -> void:
	if player_in_range and player_in_range.has_method("take_contamination_damage"):
		player_in_range.take_contamination_damage()

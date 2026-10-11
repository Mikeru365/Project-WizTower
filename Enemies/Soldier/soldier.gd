class_name Soldier extends CharacterBody2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:

	pass
	
	
func _process(delta: float) -> void:
	animation_player.play("idle_left")
	pass
	
	
func _physics_process(delta: float) -> void:

	pass
	

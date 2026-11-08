class_name Plant extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HitBox.Damaged.connect( TakeDamage )
	pass # Replace with function body.


func TakeDamage( _hurtbox : HurtBox ) -> void:
	animation_player.play("Destroy")
	await animation_player.animation_finished
	queue_free()

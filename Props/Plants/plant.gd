class_name Plant extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
const BREAK_SFX = preload("res://SFX/Props/bushes 18.wav")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HitBox.Damaged.connect( TakeDamage )
	pass


func TakeDamage( _hurtbox : HurtBox ) -> void:
	AudioManager.play_sfx(BREAK_SFX, 0.2)
	animation_player.play("Destroy")
	await animation_player.animation_finished
	queue_free()

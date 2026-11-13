class_name BossBullet extends Node2D

@export var speed : float = 150.0
@export var lifespan : float = 5.0

var direction : Vector2 = Vector2.ZERO

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurt_box: HurtBox = $HurtBox
@onready var wall_detector: Area2D = $WallDetector

func _ready() -> void:
	if animation_player.has_animation("shoot"):
		animation_player.play("shoot")
	rotation = direction.angle()
	
	hurt_box.area_entered.connect(_on_hurt_box_area_entered)
	wall_detector.body_entered.connect(_on_wall_detector_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

	lifespan -= delta
	if lifespan <= 0:
		queue_free()


func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area is HitBox:
		queue_free()

func _on_wall_detector_body_entered(_body: Node2D) -> void:
	queue_free()

extends Node2D

@export var speed: float = 150.0
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
@onready var hurt_box: HurtBox = $HurtBox
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("casted")
	get_tree().create_timer(lifetime).timeout.connect(queue_free)
	hurt_box.body_entered.connect(_on_body_entered)
	hurt_box.area_entered.connect(_on_area_entered)

func set_direction(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	queue_free()

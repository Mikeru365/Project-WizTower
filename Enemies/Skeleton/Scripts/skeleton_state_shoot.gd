class_name SkeletonStateShoot extends EnemyState

@export var anim_name : String = "ranged_attack"
@export var projectile_scene : PackedScene
@export var cooldown_after_shoot : float = 1.5

@export_category("AI")
@export var next_state : EnemyState

var _timer : float = 0.0
var _has_shot : bool = false

func Enter() -> void:
	enemy.velocity = Vector2.ZERO
	_has_shot = false
	_timer = cooldown_after_shoot
	
	if enemy.player:
		var dir = enemy.global_position.direction_to(enemy.player.global_position)
		var anim_dir = Vector2.ZERO
		if abs(dir.x) > abs(dir.y):
			anim_dir = Vector2.RIGHT if dir.x > 0 else Vector2.LEFT
		else:
			anim_dir = Vector2.DOWN if dir.y > 0 else Vector2.UP
		enemy.direction = anim_dir
		enemy.SetDirection(anim_dir)
		
	enemy.UpdateAnimation(anim_name)
	
	enemy.animation_player.animation_finished.connect(_on_animation_finished)

func Exit() -> void:
	if enemy.animation_player.animation_finished.is_connected(_on_animation_finished):
		enemy.animation_player.animation_finished.disconnect(_on_animation_finished)

func Process(_delta: float) -> EnemyState:
	if _has_shot:
		_timer -= _delta
		if _timer <= 0:
			return next_state
	return null

func shoot_arrow() -> void:
	if not projectile_scene or not enemy.player:
		return
		
	var arrow = projectile_scene.instantiate()
	arrow.global_position = enemy.global_position
	
	var dir = enemy.global_position.direction_to(enemy.player.global_position)
	arrow.direction = dir
	arrow.rotation = dir.angle()
	
	get_tree().current_scene.add_child(arrow)

func _on_animation_finished(anim: String) -> void:
	if anim.begins_with(anim_name): 
		shoot_arrow()
		_has_shot = true
		enemy.UpdateAnimation("idle")

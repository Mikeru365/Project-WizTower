class_name BossStateShoot extends EnemyState

@export var anim_name : String = "attack"
@export var attack_duration : float = 0.8

@export_category("AI")
@export var next_state : EnemyState

@export_category("Bullet Hell")
@export var bullet_scene : PackedScene
@export var num_bullets : int = 12 
@export var holes_count : int = 2
@export var bullet_speed : float = 150.0

var _timer : float = 0.0
var _has_shot : bool = false

func init() -> void:
	pass

func Enter() -> void:
	_timer = attack_duration
	_has_shot = false
	
	enemy.velocity = Vector2.ZERO
	enemy.UpdateAnimation(anim_name)

func Process(_delta: float) -> EnemyState:
	_timer -= _delta
	
	if not _has_shot:
		_shoot_circle_with_holes()
		_has_shot = true
	
	if _timer <= 0:
		return next_state
		
	return null

func Physics(_delta: float) -> EnemyState:
	return null

func _shoot_circle_with_holes() -> void:
	if not bullet_scene:
		push_error("Brak przypisanej sceny pocisku w BossStateBulletHell!")
		return
		
	var current_scene = get_tree().current_scene
	if not current_scene:
		return

	var angle_step = (PI * 2.0) / num_bullets
	
	var hole_indices = []
	for i in range(holes_count):
		var random_index = randi() % num_bullets
		while hole_indices.has(random_index):
			random_index = randi() % num_bullets
		hole_indices.append(random_index)
	
	for i in range(num_bullets):
		if hole_indices.has(i):
			continue
			
		var bullet = bullet_scene.instantiate()
		
		bullet.global_position = enemy.global_position
		
		var current_angle = i * angle_step
		var bullet_dir = Vector2(cos(current_angle), sin(current_angle))
		
		if "direction" in bullet:
			bullet.direction = bullet_dir
		if "speed" in bullet:
			bullet.speed = bullet_speed
		
		bullet.rotation = current_angle
		current_scene.add_child.call_deferred(bullet)

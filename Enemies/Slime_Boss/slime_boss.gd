class_name Slime_Boss extends Enemy


func _ready() -> void:
	hp = 20
	super._ready()

func _process(_delta: float) -> void:
	pass
	
func _physics_process(_delta: float) -> void:
	move_and_slide()
	
	if velocity.x != 0:
		sprite.scale.x = -1 if velocity.x < 0 else 1

func UpdateAnimation(state_anim_name : String) -> void:
	animation_player.play(state_anim_name)

func _take_damage(hurt_box : HurtBox) -> void:
	if invulnerable:
		return
		
	hp -= hurt_box.damage
	
	if hp > 0:
		EnemyDamaged.emit(hurt_box)
	else:
		EnemyDestroyed.emit(hurt_box)

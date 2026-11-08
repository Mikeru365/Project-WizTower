class_name SkeletontateDestroy extends EnemyStateDestory

@onready var hurt_box: HurtBox = $"../../HurtBox"

func Enter() -> void:
	hurt_box.set_deferred("monitoring", false)
	super.Enter()

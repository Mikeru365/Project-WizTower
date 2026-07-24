class_name Heart_GUI extends Control

@onready var sprite: Sprite2D = $Sprite2D

func value_changed( value : int ) -> void:
	match value:
		0:
			sprite.frame = 2
		1:
			sprite.frame = 1
		2:
			sprite.frame = 0

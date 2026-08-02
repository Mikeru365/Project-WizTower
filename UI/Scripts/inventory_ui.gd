extends Control

@onready var inv = preload("res://UI/Scenes/player_inventory.tres")
@onready var slots: Array = $NinePatchRect/GridContainer.get_children()

var is_open = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	close()
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inv"):
		if is_open:
			close()
		else:
			open()

func open() -> void:
	self.visible = true
	is_open = true

func close() -> void:
	visible = false
	is_open = false
	

extends Control

@onready var inv = preload("res://UI/Scenes/player_inventory.tres")
@onready var slots: Array = $NinePatchRect/GridContainer.get_children()

@export var is_embedded: bool = false

var is_open = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if inv:
		inv.inventory_updated.connect(update_inventory_slots)
	update_inventory_slots()
	if not is_embedded:
		close()
	else:
		open()
	
func update_inventory_slots():
	for i in range(min(inv.items.size(), slots.size())):
		slots[i].update(inv.items[i])
	
func _process(delta: float) -> void:
	if is_embedded:
		return
		
	if Input.is_action_just_pressed("inv"):
		if is_open:
			close()
		else:
			open()
		

func open() -> void:
	if is_embedded:
		visible = true
		is_open = true
		return
		
	get_parent().get_parent().visible = true
	is_open = true

func close() -> void:
	if is_embedded:
		visible = false
		is_open = false
		return
		
	get_parent().get_parent().visible = false
	is_open = false
	

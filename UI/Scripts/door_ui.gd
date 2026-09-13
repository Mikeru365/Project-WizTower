class_name DoorUI extends Control

@onready var count_label: Label = $CountLabel
@onready var item_icon: Sprite2D = $PanelContainer/ItemIcon

func setup(item: Item, current: int, required: int) -> void:
	if item and item_icon:
		item_icon.texture = item.texture
	
	if count_label:
		count_label.text = str(current) + " / " + str(required)

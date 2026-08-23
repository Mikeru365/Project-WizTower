extends Panel

@onready var item_visual: Sprite2D = $CenterContainer/Panel/item_display
@onready var count_display: Label = $CenterContainer/Panel/count_display

func update(item_stack: ItemStack):
	if !item_stack or !item_stack.item:
		item_visual.visible = false
		if count_display: count_display.text = ""
	else:
		item_visual.visible = true
		item_visual.texture = item_stack.item.texture
		if count_display:
			count_display.text = str(item_stack.count) if item_stack.count > 1 else ""
	
	return

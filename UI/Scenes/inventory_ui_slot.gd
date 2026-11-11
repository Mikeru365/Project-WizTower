extends Panel

@onready var item_visual: Sprite2D = $CenterContainer/Panel/item_display
@onready var count_display: Label = $CenterContainer/Panel/count_display
@onready var sprite_2d: Sprite2D = $Sprite2D

const NORMAL_SCALE := Vector2(1.0, 1.0)
const HOVER_SCALE := Vector2(1.15, 1.15)

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	pivot_offset = size / 2.0
	scale = NORMAL_SCALE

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

func _on_mouse_entered() -> void:
	scale = HOVER_SCALE
	if sprite_2d:
		sprite_2d.visible = true

func _on_mouse_exited() -> void:
	scale = NORMAL_SCALE

func _on_focus_entered() -> void:
	scale = HOVER_SCALE
	if sprite_2d:
		sprite_2d.visible = true

func _on_focus_exited() -> void:
	scale = NORMAL_SCALE

class_name TableUI extends Control

@onready var req_icon: Sprite2D = $RequiredIcon
@onready var req_label: Label = $RequiredLabel
@onready var reward_icon: Sprite2D = $RewardIcon
@onready var reward_label: Label = $RewardLabel

func setup(req_item: Item, current: int, required: int, rew_item: Item, rew_count: int) -> void:
	req_icon.texture = req_item.texture
	req_label.text = str(current) + " / " + str(required)
	reward_icon.texture = rew_item.texture
	reward_label.text = "x" + str(rew_count)

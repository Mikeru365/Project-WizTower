class_name TableUI extends Control

@onready var req_icon: Sprite2D = $PanelContainer/HBoxContainer/Panel/CenterContainer/RequiredIcon
@onready var req_label: Label = $PanelContainer/HBoxContainer/RequiredLabel
@onready var reward_icon: Sprite2D =$PanelContainer/HBoxContainer/Panel2/CenterContainer/RewardIcon
@onready var reward_label: Label = $PanelContainer/HBoxContainer/RewardLabel

func setup(req_item: Item, current: int, required: int, rew_item: Item, rew_count: int) -> void:
	req_icon.texture = req_item.texture
	req_label.text = str(current) + " / " + str(required)
	reward_icon.texture = rew_item.texture
	reward_label.text = "x" + str(rew_count)

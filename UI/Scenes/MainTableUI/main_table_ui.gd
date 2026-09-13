class_name MainTableUI extends Control

@onready var req_icon_1: Sprite2D = $HBoxContainer/VBoxContainer/HBoxContainer/Panel/RequiredIcon1
@onready var req_label_1: Label = $HBoxContainer/VBoxContainer/HBoxContainer/RequiredLabel1
@onready var req_icon_2: Sprite2D = $HBoxContainer/VBoxContainer/HBoxContainer2/Panel2/RequiredIcon2
@onready var req_label_2: Label = $HBoxContainer/VBoxContainer/HBoxContainer2/RequiredLabel2
@onready var req_icon_3: Sprite2D = $HBoxContainer/VBoxContainer/HBoxContainer3/Panel3/RequiredIcon3
@onready var req_label_3: Label = $HBoxContainer/VBoxContainer/HBoxContainer3/RequiredLabel3
@onready var reward_icon: Sprite2D = $HBoxContainer/GridContainer/Panel4/RewardIcon
@onready var reward_label: Label = $HBoxContainer/GridContainer/Panel4/RewardLabel

func setup(req_items: Array[Item], currents: Array[int], reqs: Array[int], rew_item: Item, rew_count: int) -> void:
	# Slot 1
	req_icon_1.texture = req_items[0].texture
	req_label_1.text = str(currents[0]) + " / " + str(reqs[0])
	
	# Slot 2
	req_icon_2.texture = req_items[1].texture
	req_label_2.text = str(currents[1]) + " / " + str(reqs[1])
		
	# Slot 3
	req_icon_3.texture = req_items[2].texture
	req_label_3.text = str(currents[2]) + " / " + str(reqs[2])
	
	# Prize
	if rew_item:
		reward_icon.texture = rew_item.texture
		reward_label.text = "x" + str(rew_count)

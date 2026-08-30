class_name MainTableUI extends Control

@onready var req_icon_1: Sprite2D = $RequiredIcon1
@onready var req_label_1: Label = $RequiredLabel1
@onready var req_icon_2: Sprite2D = $RequiredIcon2
@onready var req_label_2: Label = $RequiredLabel2
@onready var req_icon_3: Sprite2D = $RequiredIcon3
@onready var req_label_3: Label = $RequiredLabel3
@onready var reward_icon: Sprite2D = $RewardIcon
@onready var reward_label: Label = $RewardLabel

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

extends Control

@onready var progress_label: Label = $ColorRect/HBoxContainer/VBoxContainer/ProgressLabel
@onready var progress_bar: ProgressBar = $ColorRect/HBoxContainer/VBoxContainer/TrashProgressBar
@onready var selected_info_label: Label = $ColorRect/HBoxContainer/VBoxContainer/SelectedInfoLabel
@onready var deposit_button: Button = $ColorRect/HBoxContainer/VBoxContainer/DepositButton
@onready var amount_slider: HSlider = $ColorRect/HBoxContainer/VBoxContainer/AmountSlider
@onready var amount_label: Label = $ColorRect/HBoxContainer/VBoxContainer/AmountLabel
@onready var player_inventory_ui = $ColorRect/HBoxContainer/Inventory_UI

var trash_bin_reference: TrashBin = null
var selected_item: Item = null
var selected_amount: int = 1
var max_available_amount: int = 1

func setup_bin(bin: TrashBin) -> void:
	trash_bin_reference = bin
	refresh_ui()

func _ready() -> void:
	if deposit_button:
		deposit_button.pressed.connect(_on_deposit_pressed)
		deposit_button.disabled = true
	
	if amount_slider:
		amount_slider.value_changed.connect(_on_amount_slider_changed)
		amount_slider.editable = false
		amount_slider.value = 1
	
	connect_inventory_slots()

func refresh_ui() -> void:
	if not trash_bin_reference:
		return
		
	if progress_label:
		var format_string = progress_label.text
		if not "%d" in format_string:
			format_string = "%d / %d"
		progress_label.text = format_string % [trash_bin_reference.current_deposited_total, trash_bin_reference.target_total_count]
		
	if progress_bar:
		progress_bar.max_value = trash_bin_reference.target_total_count
		progress_bar.value = trash_bin_reference.current_deposited_total

func connect_inventory_slots() -> void:
	if not player_inventory_ui:
		return
		
	var grid = player_inventory_ui.get_node_or_null("NinePatchRect/GridContainer")
	if not grid:
		return
		
	var slots = grid.get_children()
	for i in range(slots.size()):
		var slot_node = slots[i]
		if not slot_node.is_connected("gui_input", _on_slot_gui_input):
			slot_node.gui_input.connect(_on_slot_gui_input.bind(i))

func _on_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not PlayerManager.player or not PlayerManager.player.inv:
			return
			
		var player_inv = PlayerManager.player.inv
		if slot_index < player_inv.items.size():
			var item_stack = player_inv.items[slot_index]
			
			if item_stack and item_stack.item != null:
				if item_stack.item.is_craftable:
					selected_item = item_stack.item
					max_available_amount = item_stack.count
					selected_amount = 1 
					
					if amount_slider:
						amount_slider.min_value = 1
						amount_slider.max_value = max_available_amount
						amount_slider.value = 1
						amount_slider.editable = true
						amount_slider.visible = true
						
					update_selection_text()
					deposit_button.disabled = false
				else:
					selected_info_label.text = "This item is not craftable!"
					disable_selection()
			else:
				selected_info_label.text = "Empty slot."
				disable_selection()

func _on_amount_slider_changed(value: float) -> void:
	selected_amount = int(value)
	update_selection_text()

func update_selection_text() -> void:
	if selected_item:
		selected_info_label.text = "Selected: %s" % selected_item.item_name
		if amount_label:
			amount_label.text = "Amount to deposit: %d / %d" % [selected_amount, max_available_amount]

func disable_selection() -> void:
	selected_item = null
	selected_amount = 1
	deposit_button.disabled = true
	if amount_slider:
		amount_slider.editable = false
		amount_slider.value = 1
	if amount_label:
		amount_label.text = ""

func _on_deposit_pressed() -> void:
	if selected_item and trash_bin_reference:
		trash_bin_reference.deposit_item(selected_item, selected_amount)
		disable_selection()
		selected_info_label.text = "Select an item from the inventory"
		refresh_ui()

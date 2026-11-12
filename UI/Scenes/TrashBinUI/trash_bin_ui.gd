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
var selected_slot_index: int = -1
var selected_amount: int = 1
var max_available_amount: int = 1
var progress_format: String = "%d / %d"


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	if progress_label and "%d" in progress_label.text:
		progress_format = progress_label.text

	if deposit_button:
		deposit_button.pressed.connect(_on_deposit_pressed)
		deposit_button.disabled = true
		deposit_button.text = "Deposit"

	if amount_slider:
		amount_slider.value_changed.connect(_on_amount_slider_changed)
		amount_slider.step = 1
		amount_slider.min_value = 1
		amount_slider.max_value = 1
		amount_slider.value = 1
		amount_slider.editable = false
		amount_slider.focus_mode = Control.FOCUS_ALL
		amount_slider.focus_neighbor_left = amount_slider.get_path()
		amount_slider.focus_neighbor_right = amount_slider.get_path()

	if selected_info_label:
		selected_info_label.text = "Choose an item from your inventory"

	connect_inventory_slots()
	refresh_ui()
	call_deferred("_grab_initial_focus")


func setup_bin(bin: TrashBin) -> void:
	trash_bin_reference = bin

	if PlayerManager.player:
		PlayerManager.player.can_move = false

	if is_node_ready():
		refresh_ui()
		call_deferred("_grab_initial_focus")


func _get_slots_grid() -> Node:
	if not player_inventory_ui:
		return null
	return player_inventory_ui.get_node_or_null("NinePatchRect/GridContainer")


func _grab_initial_focus() -> void:
	var grid = _get_slots_grid()
	if grid and grid.get_child_count() > 0:
		var first_slot = grid.get_child(0)
		if first_slot is Control:
			first_slot.grab_focus()
			return
	if deposit_button:
		deposit_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("close") or event.is_action_pressed("ui_cancel"):
		if trash_bin_reference and trash_bin_reference.has_method("hide_bin_ui"):
			trash_bin_reference.hide_bin_ui()
		else:
			get_tree().paused = false
			if PlayerManager.player:
				PlayerManager.player.can_move = true
			queue_free()
		get_viewport().set_input_as_handled()
		return

	if amount_slider and amount_slider.has_focus() and amount_slider.editable:
		if event.is_action_pressed("ui_left"):
			amount_slider.value = max(amount_slider.min_value, amount_slider.value - 1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right"):
			amount_slider.value = min(amount_slider.max_value, amount_slider.value + 1)
			get_viewport().set_input_as_handled()


func refresh_ui() -> void:
	if not trash_bin_reference:
		return

	if progress_label:
		progress_label.text = progress_format % [
			trash_bin_reference.current_deposited_total,
			trash_bin_reference.target_total_count
		]

	if progress_bar:
		progress_bar.max_value = trash_bin_reference.target_total_count
		progress_bar.value = trash_bin_reference.current_deposited_total


func connect_inventory_slots() -> void:
	var grid = _get_slots_grid()
	if not grid:
		return

	var slots = grid.get_children()
	for i in range(slots.size()):
		var slot_node = slots[i]
		if slot_node is Control:
			slot_node.focus_mode = Control.FOCUS_ALL
			if not slot_node.gui_input.is_connected(_on_slot_gui_input):
				slot_node.gui_input.connect(_on_slot_gui_input.bind(i))

	setup_inventory_focus()


func _on_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	var is_mouse_click: bool = event is InputEventMouseButton \
		and event.pressed \
		and event.button_index == MOUSE_BUTTON_LEFT

	var is_accept: bool = event.is_action_pressed("ui_accept") \
		or event.is_action_pressed("accept")

	if not (is_mouse_click or is_accept):
		return

	get_viewport().set_input_as_handled()

	if not PlayerManager.player or not PlayerManager.player.inv:
		return

	var player_inv = PlayerManager.player.inv
	if slot_index >= player_inv.items.size():
		return

	var item_stack = player_inv.items[slot_index]

	if item_stack and item_stack.item != null:
		if item_stack.item.is_craftable:
			selected_item = item_stack.item
			selected_slot_index = slot_index
			max_available_amount = item_stack.count
			selected_amount = 1

			if amount_slider:
				amount_slider.min_value = 1
				amount_slider.max_value = max_available_amount
				amount_slider.value = 1
				amount_slider.editable = true
				amount_slider.visible = true
				amount_slider.grab_focus()

			update_selection_text()
			if deposit_button:
				deposit_button.disabled = false
		else:
			if selected_info_label:
				selected_info_label.text = "This item is not craftable"
			disable_selection()
	else:
		if selected_info_label:
			selected_info_label.text = "Empty slot."
		disable_selection()


func _on_amount_slider_changed(value: float) -> void:
	selected_amount = int(value)
	update_selection_text()


func update_selection_text() -> void:
	if selected_item:
		if selected_info_label:
			selected_info_label.text = "Selected: %s" % selected_item.item_name
		if amount_label:
			amount_label.text = "Amount to deposit: %d / %d" % [selected_amount, max_available_amount]


func disable_selection() -> void:
	selected_item = null
	selected_slot_index = -1
	selected_amount = 1
	if deposit_button:
		deposit_button.disabled = true
	if amount_slider:
		amount_slider.editable = false
		amount_slider.value = 1
	if amount_label:
		amount_label.text = ""


func _on_deposit_pressed() -> void:
	if selected_item and trash_bin_reference:
		var slot_to_refocus := selected_slot_index

		trash_bin_reference.deposit_item(selected_item, selected_amount)
		disable_selection()
		if selected_info_label:
			selected_info_label.text = "Select an item from the inventory"
		refresh_ui()

		var grid = _get_slots_grid()
		if grid and slot_to_refocus >= 0 and slot_to_refocus < grid.get_child_count():
			var slot = grid.get_child(slot_to_refocus)
			if slot is Control:
				slot.grab_focus()


func setup_inventory_focus() -> void:
	var grid = _get_slots_grid()
	if not grid:
		return

	var slots = grid.get_children()
	var columns: int = grid.columns
	var total_slots: int = slots.size()

	for i in range(total_slots):
		var current_slot = slots[i] as Control
		if not current_slot:
			continue

		current_slot.focus_mode = Control.FOCUS_ALL

		if i % columns > 0:
			current_slot.focus_neighbor_left = slots[i - 1].get_path()
		else:
			current_slot.focus_neighbor_left = current_slot.get_path()

		if (i + 1) % columns > 0 and i + 1 < total_slots:
			current_slot.focus_neighbor_right = slots[i + 1].get_path()
		else:
			current_slot.focus_neighbor_right = current_slot.get_path()

		if i - columns >= 0:
			current_slot.focus_neighbor_top = slots[i - columns].get_path()
		else:
			current_slot.focus_neighbor_top = current_slot.get_path()

		if i + columns < total_slots:
			current_slot.focus_neighbor_bottom = slots[i + columns].get_path()
		else:
			if amount_slider and amount_slider.visible:
				current_slot.focus_neighbor_bottom = amount_slider.get_path()
			elif deposit_button:
				current_slot.focus_neighbor_bottom = deposit_button.get_path()

	if amount_slider and total_slots > 0:
		amount_slider.focus_neighbor_top = slots[max(0, total_slots - columns)].get_path()
		if deposit_button:
			amount_slider.focus_neighbor_bottom = deposit_button.get_path()

	if deposit_button:
		deposit_button.focus_mode = Control.FOCUS_ALL
		if amount_slider and amount_slider.visible:
			deposit_button.focus_neighbor_top = amount_slider.get_path()
		elif total_slots > 0:
			deposit_button.focus_neighbor_top = slots[0].get_path()

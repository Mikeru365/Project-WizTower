class_name Inventory extends Resource

signal inventory_updated

@export var max_capacity: int = 20
@export var items: Array[ItemStack]

func _init() -> void:
	if items.is_empty():
		for slot in max_capacity:
			items.append(ItemStack.new(null, 0))


## Adds an ItemStack to the inventory. 
## Returns any leftover ItemStack if the inventory is full or cannot hold it all.
func add_item(new_stack: ItemStack) -> ItemStack:
	if not new_stack or new_stack.item == null or new_stack.count <= 0:
		return null

	# Zapewnij, że tablica ma odpowiednią wielkość i nie zawiera nulli
	if items.size() < max_capacity:
		items.resize(max_capacity)

	for i in range(items.size()):
		if items[i] == null:
			items[i] = ItemStack.new(null, 0)

	# 1. Try to stack with existing matching items if stackable
	if new_stack.item.is_stackable:
		for slot in items:
			if slot and slot.item == new_stack.item:
				var space_in_slot = new_stack.item.max_stack_size - slot.count
				if space_in_slot > 0:
					var amount_to_add = min(new_stack.count, space_in_slot)
					slot.count += amount_to_add
					new_stack.count -= amount_to_add
					
					if new_stack.count <= 0:
						inventory_updated.emit()
						return null

	# 2. Find empty slots for remaining count
	if new_stack.count > 0:
		for i in range(items.size()):
			if items[i].item == null or items[i].count <= 0:
				var amount_to_add = new_stack.count
				if new_stack.item.is_stackable:
					amount_to_add = min(new_stack.count, new_stack.item.max_stack_size)
				else:
					amount_to_add = 1 # Non-stackable items take 1 slot per item
				
				items[i].item = new_stack.item
				items[i].count = amount_to_add
				new_stack.count -= amount_to_add
				
				if new_stack.count <= 0:
					inventory_updated.emit()
					return null

	inventory_updated.emit()
	return new_stack if new_stack.count > 0 else null

## Removes a specific count of an item from the inventory.
func remove_item(item: Item, count: int) -> void:
	if not item or count <= 0:
		return

	var remaining_to_remove = count
	for slot in items:
		if slot and slot.item == item:
			if slot.count >= remaining_to_remove:
				slot.count -= remaining_to_remove
				remaining_to_remove = 0
				if slot.count == 0:
					slot.item = null
				break
			else:
				remaining_to_remove -= slot.count
				slot.count = 0
				slot.item = null

	inventory_updated.emit()
	

## Checks if the inventory holds at least a certain count of an item.
func has_count(item: Item, count: int) -> bool:
	if not item or count <= 0:
		return false

	var total_found = 0
	for slot in items:
		if slot and slot.item == item:
			total_found += slot.count
			if total_found >= count:
				return true
				
	return false

## Converts inventory state into a readable string format.
func _to_string() -> String:
	var result = "Inventory (Capacity: %d):\n" % max_capacity
	for i in range(items.size()):
		if items[i] and items[i].item != null:
			result += "  [%d] %s\n" % [i, items[i]._to_string()]
	return result
	

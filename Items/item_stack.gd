class_name ItemStack extends Resource

signal item_changed(item: Item)

static  var max_count := 100

var item : Item:
	set(val):
		item = val
		item_changed.emit(val)
		
var count : int

func _init(item: Item, count: int = 0):
	self.item = item
	self.count = count
	pass

#func is_empty() -> bool:
#	return true
	
	
func _to_string() -> String:
	return "Item: " + str(item) + " - " + str(count)

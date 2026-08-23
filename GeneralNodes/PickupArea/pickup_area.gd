class_name Pickup_Area extends Area2D

@export var item: Item 
@export var count: int = 1 
@export var is_instant_use: bool = false

@export_group("Randomization")
@export var randomize_count: bool = false
@export var min_count: int = 1
@export var max_count: int = 5

@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	if randomize_count:
		count = randi_range(min_count, max_count)

	if item and item.texture:
		sprite_2d.texture = item.texture
	else:
		print("Ostrzeżenie: ItemPickup nie ma przypisanego przedmiotu lub tekstury!")
	
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		
		if item and item.is_instant_use:
			item.use_effect(body)
			queue_free()
			return
			
		if "inv" in body and body.inv:
			var stack_to_add = ItemStack.new(item, count)
			var leftover = body.inv.add_item(stack_to_add)
			
			if leftover == null or leftover.count < count:

				if leftover == null or leftover.count <= 0:
					queue_free()
				else:
					count = leftover.count

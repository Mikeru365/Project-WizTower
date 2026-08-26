class_name EnemyDropData extends Resource

@export var item: Item
@export var min_count: int = 1
@export var max_count: int = 3
@export_range(0.0, 1.0) var drop_chance: float = 1.0

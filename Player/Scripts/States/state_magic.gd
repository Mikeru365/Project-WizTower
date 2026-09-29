class_name State_Magic extends State

var attacking : bool = false

@export var attack_sound : AudioStream
@export_range(1,20,0.5) var decelerate_speed : float = 5.0
@export var spawn_offset : float = 20.0

@onready var animation_player: AnimationPlayer = $"../../AnimationPlayer"
@onready var walk: State = $"../Walk"
@onready var idle: State = $"../Idle"

func Enter() -> void:
	var spell_data = SpellManager.get_current_spell()
	var cost = spell_data.get("mana_cost", 0)
	
	if player.mana < cost:
		print("Brak many!")
		attacking = false
		return
		
	player.UpdateAnimation("casting")
	animation_player.animation_finished.connect( EndAttack )
	
	attacking = true
	
	await get_tree().create_timer(0.2).timeout
	cast_spell(cost)
	
func Exit() -> void:
	if animation_player.animation_finished.is_connected(EndAttack):
		animation_player.animation_finished.disconnect(EndAttack)
		
	attacking = false
	
func Process( _delta : float ) -> State:
	player.velocity -= player.velocity * decelerate_speed * _delta
	
	if attacking == false:
		if player.direction == Vector2.ZERO:
			return idle
		else:
			return walk
	return null

func cast_spell(cost: int) -> void:
	player.consume_mana(cost)
	
	var spell_data = SpellManager.get_current_spell()
	if spell_data["scene"] != null:
		var spell_instance = spell_data["scene"].instantiate()
		get_tree().current_scene.add_child(spell_instance)
		spell_instance.global_position = player.global_position + (player.cardinal_direction * spawn_offset)
		spell_instance.set_direction(player.cardinal_direction)

func EndAttack( _newAnimName : String ) -> void:
	attacking = false

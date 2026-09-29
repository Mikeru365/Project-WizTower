class_name PlayerHUD extends CanvasLayer

@export var heart_gui_scene : PackedScene = preload("res://HUD/Scenes/HeartGUI.tscn")

@onready var hearts_container: HBoxContainer = $HeartsContainer
@onready var contamination_bar: TextureProgressBar = $ContaminationBar
@onready var mana_bar: TextureProgressBar = $ManaBar
@onready var spell_icon: Sprite2D = $SpellContainer/Sprite2D/SpellIcon


var hearts : Array[ Heart_GUI ] = []
var player : Player
var max_hearts : int = 0
var current_hp : int = 0
var heart_value : int = 0
var new_heart : Heart_GUI
var removed_heart : Heart_GUI

func _ready() -> void:
	player = PlayerManager.player
	
	if player:
		update_hud()
		player.PlayerDamaged.connect( _on_player_damaged )
		player.connect("HealthChanged", update_hud)
		player.ManaChanged.connect(update_mana_hud)
		update_mana_hud()
		
	DungeonManager.dungeon_entered.connect(_on_dungeon_entered)
	DungeonManager.dungeon_exited.connect(_on_dungeon_exited)
	DungeonManager.contamination_updated.connect(_on_contamination_updated)
	
	if DungeonManager.is_in_dungeon:
		contamination_bar.visible = true
		contamination_bar.max_value = DungeonManager.max_contamination
		contamination_bar.value = DungeonManager.contamination_level
	else:
		contamination_bar.visible = false

	SpellManager.spell_changed.connect(_on_spell_changed)
	_on_spell_changed(SpellManager.get_current_spell())
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("change_spell"):
		SpellManager.next_spell()

func _on_spell_changed(spell: Dictionary) -> void:
	spell_icon.texture = spell["icon"]

func _on_dungeon_entered() -> void:
	contamination_bar.visible = true
	contamination_bar.value = 0

func _on_dungeon_exited() -> void:
	contamination_bar.visible = false
	contamination_bar.value = 0

func _on_contamination_updated(current: float, max_val: float) -> void:
	contamination_bar.max_value = max_val
	contamination_bar.value = current

func update_mana_hud() -> void:
	mana_bar.max_value = player.max_mana
	mana_bar.value = player.mana

func update_hud() -> void:
	if not player:
		player = PlayerManager.player
		if not player:
			return

	max_hearts = int( ceil( float(player.max_hp) / 2.0 ) )
	current_hp = player.hp

	update_max_hearts()

	for i in range( max_hearts ):
		heart_value = clamp( current_hp - (i * 2), 0, 2 )
		hearts[i].value_changed( heart_value )

func update_max_hearts() -> void:
	while hearts.size() < max_hearts:
		new_heart = heart_gui_scene.instantiate() as Heart_GUI
		hearts_container.add_child( new_heart )
		hearts.append( new_heart )

	while hearts.size() > max_hearts:
		removed_heart = hearts.pop_back()
		removed_heart.queue_free()

func _on_player_damaged( _hurt_box : HurtBox ) -> void:
	update_hud()

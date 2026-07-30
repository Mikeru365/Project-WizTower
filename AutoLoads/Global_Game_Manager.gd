extends Node

signal GamePaused( is_paused : bool )

enum GameState {
	MAIN_MENU,
	OPTIONS_MENU,
	PLAYING,
	PAUSED,
	GAME_OVER
}

var current_state: GameState = GameState.MAIN_MENU
var previous_state: GameState = GameState.PLAYING

var pause_menu_instance: Node = null

@export_file("*.tscn") var main_menu_scene: String = "res://Menus/Scenes/MainMenu.tscn"
@export_file("*.tscn") var options_menu_scene: String = "res://Menus/Scenes/OptionsMenu.tscn"
@export_file("*.tscn") var pause_menu_scene: String = "res://Menus/Scenes/PauseMenu.tscn"
@export_file("*.tscn") var game_over_scene: String = "res://Menus/Scenes/GameOver.tscn"
@export_file("*.tscn") var main_game_scene: String = "res://Playground.tscn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if current_state == GameState.PLAYING:
			change_state( GameState.PAUSED )
		elif current_state == GameState.PAUSED:
			change_state( previous_state )


func toggle_pause() -> void:
	if current_state == GameState.PAUSED:
		change_state( previous_state )
	else:
		change_state( GameState.PAUSED )


func change_state( new_state: GameState ) -> void:
	if current_state != GameState.PAUSED:
		previous_state = current_state
		
	current_state = new_state
	
	match current_state:
		GameState.MAIN_MENU:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( main_menu_scene )
			
		GameState.OPTIONS_MENU:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( options_menu_scene )
			
		GameState.PLAYING:
			get_tree().paused = false
			_destroy_pause_menu()
			if get_tree().current_scene != null:
				var current_scene_path = get_tree().current_scene.scene_file_path
				if current_scene_path == main_menu_scene or current_scene_path == options_menu_scene:
					get_tree().change_scene_to_file(main_game_scene)
			GamePaused.emit( false )
			
		GameState.PAUSED:
			get_tree().paused = true
			_spawn_pause_menu()
			GamePaused.emit( true )
			
		GameState.GAME_OVER:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( game_over_scene )


func _spawn_pause_menu() -> void:
	if not is_instance_valid(pause_menu_instance):
		var packed_scene = load(pause_menu_scene)
		if packed_scene:
			pause_menu_instance = packed_scene.instantiate()
			get_tree().root.add_child(pause_menu_instance)
			

func _destroy_pause_menu() -> void:
	if is_instance_valid(pause_menu_instance):
		pause_menu_instance.queue_free()
		pause_menu_instance = null
		
#HP Restart
#func start_new_game() -> void:
#	if PlayerManager and PlayerManager.player:
#		PlayerManager.player.hp = PlayerManager.player.max_hp
#		PlayerManager.player.HealthChanged.emit()
#	
#	change_state( GameState.PLAYING )

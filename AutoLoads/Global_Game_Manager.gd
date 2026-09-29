extends Node

## Signal emitted when the game's pause state changes, passing a boolean indicating if it is paused.
signal GamePaused( is_paused : bool )

## Enumeration defining all possible game states (menus, active gameplay, pause, game over).
enum GameState {
	MAIN_MENU,
	OPTIONS_MENU,
	PLAYING,
	PAUSED,
	GAME_OVER
}

## Variable storing the current state of the game.
var current_state: GameState = GameState.MAIN_MENU
## Variable storing the previous state of the game.
var previous_state: GameState = GameState.PLAYING

## Reference to the instantiated pause menu node, if currently active.
var pause_menu_instance: Node = null

## File path to the main menu scene file.
@export_file("*.tscn") var main_menu_scene: String = "res://Menus/Scenes/MainMenu.tscn"
## File path to the options menu scene file.
@export_file("*.tscn") var options_menu_scene: String = "res://Menus/Scenes/OptionsMenu.tscn"
## File path to the pause menu scene file.
@export_file("*.tscn") var pause_menu_scene: String = "res://Menus/Scenes/PauseMenu.tscn"
## File path to the game over scene file.
@export_file("*.tscn") var game_over_scene: String = "res://Menus/Scenes/GameOver.tscn"
## File path to the primary gameplay scene file.
@export_file("*.tscn") var main_game_scene: String = "res://Playground.tscn"

@export var menu_music: AudioStream = preload("res://Music/foggysunrise-glass-gardens-loop-371924.mp3")
var main_game_music: AudioStream = preload("res://Music/big_reggie-zelda-style-343928.mp3")


## Called automatically by the Godot engine when the node enters the scene tree.
func _ready() -> void:
	# Set process mode to always process, ensuring the manager remains active during pauses.
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	AudioManager.play_music(menu_music)
	


## Handles unhandled input events
func _unhandled_input(event: InputEvent) -> void:
	# Check if the action mapped to pausing was pressed.
	if event.is_action_pressed("pause"):
		if current_state == GameState.PLAYING:
			change_state( GameState.PAUSED )
		elif current_state == GameState.PAUSED:
			change_state( previous_state )


## Toggles the pause state between paused and the previous active game state.
func toggle_pause() -> void:
	if current_state == GameState.PAUSED:
		change_state( previous_state )
	else:
		change_state( GameState.PAUSED )


## Changes the current game state, updating tree pausing, scenes, and spawning/destroying menus accordingly.
func change_state( new_state: GameState ) -> void:
	if current_state != GameState.PAUSED:
		previous_state = current_state
		
	current_state = new_state
	
	match current_state:
		GameState.MAIN_MENU:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( main_menu_scene )
			AudioManager.play_music(menu_music)
			
		GameState.OPTIONS_MENU:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( options_menu_scene )
			AudioManager.play_music(menu_music)
			
		GameState.PLAYING:
			get_tree().paused = false
			_destroy_pause_menu()
			
			if not LevelManager.is_loading_save:
				var starting_new_game = false
				
				if get_tree().current_scene != null:
					var current_scene_path = get_tree().current_scene.scene_file_path
					if current_scene_path == main_menu_scene or current_scene_path == options_menu_scene:
						get_tree().change_scene_to_file(main_game_scene)
						starting_new_game = true
						
				if starting_new_game:
					if main_game_music:
						AudioManager.play_music(main_game_music, true) 
					else:
						AudioManager.stop_music()
				else:
					AudioManager.resume_level_music()
			else:
				LevelManager.is_loading_save = false
				
			GamePaused.emit( false )
			
		GameState.PAUSED:
			get_tree().paused = true
			_spawn_pause_menu()
			GamePaused.emit( true )
			AudioManager.play_music(menu_music)
			
			
		GameState.GAME_OVER:
			get_tree().paused = false
			_destroy_pause_menu()
			get_tree().change_scene_to_file( game_over_scene )
			AudioManager.play_music(menu_music)
			


## Instantiates and adds the pause menu scene directly to the root of the scene tree if it doesn't already exist.
func _spawn_pause_menu() -> void:
	if not is_instance_valid(pause_menu_instance):
		var packed_scene = load(pause_menu_scene)
		if packed_scene:
			pause_menu_instance = packed_scene.instantiate()
			get_tree().root.add_child(pause_menu_instance)
			

## Frees and clears the reference to the pause menu instance if it is currently active.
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

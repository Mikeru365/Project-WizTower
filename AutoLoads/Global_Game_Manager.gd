extends Node

enum GameState {
	MAIN_MENU,
	OPTIONS_MENU,
	PLAYING,
	PAUSED,
	GAME_OVER
}

var current_state: GameState = GameState.MAIN_MENU

@export_file("*.tscn") var main_menu_scene: String = "res://Menus/Scenes/MainMenu.tscn"
@export_file("*.tscn") var options_menu_scene: String = "res://Menus/Scenes/OptionsMenu.tscn"
@export_file("*.tscn") var pause_menu_scene: String = "res://Menus/Scenes/PauseMenu.tscn"
@export_file("*.tscn") var game_over_scene: String = "res://Menus/Scenes/GameOver.tscn"
@export_file("*.tscn") var main_game_scene: String = "res://Playground.tscn"


func change_state( new_state: GameState ) -> void:
	current_state = new_state
	
	match current_state:
		GameState.MAIN_MENU:
			get_tree().paused = false
			get_tree().change_scene_to_file( main_menu_scene )
			
		GameState.OPTIONS_MENU:
			get_tree().paused = false
			get_tree().change_scene_to_file( options_menu_scene )
			
		GameState.PLAYING:
			get_tree().paused = false
			get_tree().change_scene_to_file( main_game_scene )
			
		GameState.PAUSED:
			get_tree().paused = true
			get_tree().change_scene_to_file( pause_menu_scene )
			
			
		GameState.GAME_OVER:
			get_tree().paused = false
			get_tree().change_scene_to_file( game_over_scene )
			
			
#HP Restart
#func start_new_game() -> void:
#	if PlayerManager and PlayerManager.player:
#		PlayerManager.player.hp = PlayerManager.player.max_hp
#		PlayerManager.player.HealthChanged.emit()
#	
#	change_state( GameState.PLAYING )

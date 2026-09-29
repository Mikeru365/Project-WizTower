class_name Option_Menu extends Control

@onready var leave_button: Button = $LeaveButton

@onready var music_slider: HSlider = $MusicSlider
@onready var sfx_slider: HSlider = $SfxSlide

const GameState = GameManager.GameState

func _ready() -> void:
	leave_button.pressed.connect(_leave_to_main_menu)
	leave_button.grab_focus()
	
	music_slider.max_value = 1.0
	music_slider.step = 0.01
	music_slider.value = AudioManager.get_volume(AudioManager.BUS_MUSIC)
	music_slider.value_changed.connect(_on_music_slider_value_changed)
	
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.01
	sfx_slider.value = AudioManager.get_volume(AudioManager.BUS_SFX)
	sfx_slider.value_changed.connect(_on_sfx_slider_value_changed)

func _leave_to_main_menu() -> void:
	GameManager.change_state(GameState.MAIN_MENU)

func _on_music_slider_value_changed(value: float) -> void:
	AudioManager.set_volume(AudioManager.BUS_MUSIC, value)

func _on_sfx_slider_value_changed(value: float) -> void:
	AudioManager.set_volume(AudioManager.BUS_SFX, value)

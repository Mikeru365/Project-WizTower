extends Node

const BUS_MASTER = "Master"
const BUS_MUSIC = "Music"
const BUS_SFX = "SFX"

var music_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = BUS_MUSIC
	add_child(music_player)


func play_music(new_stream: AudioStream) -> void:
	if music_player.stream == new_stream and music_player.playing:
		return 
		
	music_player.stream = new_stream
	music_player.play()


func stop_music() -> void:
	music_player.stop()


func play_sfx(stream: AudioStream, pitch_variance: float = 0.0) -> void:
	if not stream: return
	
	var sfx_player = AudioStreamPlayer.new()
	sfx_player.stream = stream
	sfx_player.bus = BUS_SFX
	
	if pitch_variance > 0.0:
		sfx_player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
		
	add_child(sfx_player)
	sfx_player.play()
	
	sfx_player.finished.connect(func(): sfx_player.queue_free())

func set_volume(bus_name: String, value_linear: float) -> void:
	var bus_index = AudioServer.get_bus_index(bus_name)
	
	if value_linear <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value_linear))

func get_volume(bus_name: String) -> float:
	var bus_index = AudioServer.get_bus_index(bus_name)
	
	if AudioServer.is_bus_mute(bus_index):
		return 0.0
		
	return db_to_linear(AudioServer.get_bus_volume_db(bus_index))

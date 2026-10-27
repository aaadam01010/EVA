extends Node

var player := AudioStreamPlayer.new()
var current_stream: AudioStream = null

func _ready():
	add_child(player)
	player.bus = "Master"  # cámbialo a "Music" si tienes ese bus

func play_music(stream: AudioStream, volume_db: float = 0.0):
	if stream == current_stream and player.playing:
		return
	current_stream = stream
	player.stream = stream
	player.volume_db = volume_db
	player.play()

func stop_music():
	player.stop()
	current_stream = null

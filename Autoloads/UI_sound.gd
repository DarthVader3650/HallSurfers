extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func reproducir(sonido: AudioStream, bus: String = "SFX") -> void:
	var player := AudioStreamPlayer.new()
	player.stream = sonido
	player.bus = bus
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

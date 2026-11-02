extends Node

const sonido_botones = preload("res://Audio/SoundEffects/UI/Retro12.ogg")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_boton_sonido_added)

func reproducir(sonido: AudioStream, bus: String = "SFX") -> void:
	var player := AudioStreamPlayer.new()
	player.stream = sonido
	player.bus = bus
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func _on_boton_sonido_added(nodo: Node) -> void:
	if nodo is BaseButton:
		if not nodo.mouse_entered.is_connected(sonido_hover):
			nodo.mouse_entered.connect(sonido_hover)

func sonido_hover() -> void:
	reproducir(sonido_botones)

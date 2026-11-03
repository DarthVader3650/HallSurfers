extends Node

const sonido_botones = preload("res://Audio/SoundEffects/UI/Retro12.ogg")
const acciones_navegacion = ["ui_left", "ui_right", "ui_up", "ui_down"]
const ventana_ms: int = 150

var ultimo_input_nav: int = -1000

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_boton_sonido_added)

func _input(event: InputEvent) -> void:
	for accion in acciones_navegacion:
		if event.is_action_pressed(accion, true):
			ultimo_input_nav = Time.get_ticks_msec()
			return

func reproducir(sonido: AudioStream, bus: String = "SFX", volumen: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = sonido
	player.bus = bus
	player.volume_db = volumen
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func _on_boton_sonido_added(nodo: Node) -> void:
	if nodo is BaseButton and not nodo.mouse_entered.is_connected(sonido_hover):
			nodo.mouse_entered.connect(sonido_hover)
			nodo.focus_entered.connect(_on_focus_entered)

func _on_focus_entered() -> void:
	if Time.get_ticks_msec() - ultimo_input_nav <= ventana_ms:
		sonido_hover()

func sonido_hover() -> void:
	reproducir(sonido_botones)

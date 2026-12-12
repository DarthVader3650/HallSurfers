extends Node

const sonido_botones = preload("res://Audio/SoundEffects/UI/Retro12.ogg")
const acciones_navegacion = ["ui_left", "ui_right", "ui_up", "ui_down"]
const ventana_ms: int = 150

var ultimo_input_nav: int = -1000

## Configura el singleton para operar incluso con el juego pausado y suscribe la detección
## global de nuevos nodos añadidos al árbol de escenas.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_boton_sonido_added)

## Registra la marca de tiempo cada vez que el jugador presiona una tecla o dirección de navegación UI.
func _input(event: InputEvent) -> void:
	for accion in acciones_navegacion:
		if event.is_action_pressed(accion, true):
			ultimo_input_nav = Time.get_ticks_msec()
			return

## Instancia un reproductor de audio temporal en el bus y volumen indicados, reproduce
## el efecto sonoro y libera automáticamente el nodo al finalizar.
func reproducir(sonido: AudioStream, bus: String = "SFX", volumen: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = sonido
	player.bus = bus
	player.volume_db = volumen
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

## Conecta automáticamente las señales `mouse_entered` y `focus_entered` de cualquier botón
## que se agregue dinámicamente a la escena para dotarlo de retroalimentación sonora.
func _on_boton_sonido_added(nodo: Node) -> void:
	if nodo is BaseButton and not nodo.mouse_entered.is_connected(sonido_hover):
			nodo.mouse_entered.connect(sonido_hover)
			nodo.focus_entered.connect(_on_focus_entered)

## Reproduce el sonido de navegación solo si el cambio de foco ocurrió dentro de `ventana_ms`
## tras una pulsación direccional explícita del usuario.
func _on_focus_entered() -> void:
	if Time.get_ticks_msec() - ultimo_input_nav <= ventana_ms:
		sonido_hover()

## Reproduce el efecto sonoro estándar de selección/desplazamiento sobre botones.
func sonido_hover() -> void:
	reproducir(sonido_botones)

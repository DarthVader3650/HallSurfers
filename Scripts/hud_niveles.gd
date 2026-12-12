extends CanvasLayer

@onready var puntuacion_partida: Label = %PuntuacionPartida
@onready var monedas_partida: Label = %MonedasPartida
@onready var distancia_partida: Label = %DistanciaPartida
@onready var tiempo_partida: Label = %TiempoPartida
@onready var player: CharacterBody3D = $"../Player"
@onready var warning: TextureRect = %Warning
@onready var warning_2: TextureRect = %Warning_2
@onready var checkpoint_flag: TextureRect = %CheckpointFlag
@onready var contador_choques: Label = %ContadorChoques
@onready var left_slider: HSlider = %LeftSlider
@onready var right_slider: HSlider = %RightSlider

var game_time: float = 0.0
var game_start: bool = false
var user: Game.UserData = Game.get_current_user()
var puntuacion_actual: int
var actualizar_valores: bool
var valor_a_restar: int
var checkpoints_mostrados: Array[int] = []

const warning_sound = preload("res://Audio/SoundEffects/Gameplay/sci_fi_error.wav")
const checkpoint_sound = preload("res://Audio/SoundEffects/Gameplay/match_synth_2.wav")

## Conecta las señales globales del nivel (advertencias, checkpoints, choques y reinicio de HUD)
## y espera 3.9 segundos antes de iniciar la actualización de métricas.
func _ready() -> void:
	actualizar_valores = false
	valor_a_restar = 0
	GlobalSignal.warning_brazo.connect(mostrar_advertencia.bind(warning))
	GlobalSignal.warning_codo.connect(mostrar_advertencia.bind(warning_2))
	GlobalSignal.reiniciar_valores_hud.connect(actualizar_valores_hud)
	GlobalSignal.llego_a_checkpoint.connect(mostrar_checkpoints)
	GlobalSignal.hubo_choque.connect(efecto_contador)
	await get_tree().create_timer(3.9).timeout
	game_start = true

## Actualiza en cada fotograma de física el puntaje (aplicando penalización por checkpoint
## si corresponde), monedas, distancia recorrida, cronómetro y barras angulares de ambos Joy-Con.
func _physics_process(delta: float) -> void:
	if game_start:
		if actualizar_valores:
			puntuacion_actual = player.monedas_recolectadas*10 + (-int(player.position.z))*10 - valor_a_restar
		else:
			puntuacion_actual = player.monedas_recolectadas*10 + (-int(player.position.z))*10
		monedas_partida.text = "Monedas: " + str(player.monedas_recolectadas)
		distancia_partida.text = "Distancia: " + str(-int(player.position.z)) + " m"
		puntuacion_partida.text = "Puntuación: " + str(puntuacion_actual)
		game_time += delta
		tiempo_partida.text = "Tiempo: " + str(int(game_time)) + " s"
		left_slider.value = player.inclinacion_codo_difference_left
		right_slider.value = player.inclinacion_codo_difference_right

## Reproduce una alerta sonora, activa vibración háptica en ambos Joy-Con y anima
## el ícono de advertencia postural durante 5.5 segundos.
func mostrar_advertencia(imagen: TextureRect) -> void:
	UiSound.reproducir(warning_sound, "Warnings")
	Input.start_joy_vibration(0, 0.4, 0.4, 1.0)
	Input.start_joy_vibration(1, 0.4, 0.4, 1.0)
	var tween = create_tween()
	tween.tween_property(imagen, "modulate:a", 1.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.set_loops()
	tween.tween_property(imagen, "scale", Vector2(1.5, 1.5), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(imagen, "scale", Vector2(1.0, 1.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	await get_tree().create_timer(5.5).timeout
	tween.kill()
	var tween_2 = create_tween()
	tween_2.tween_property(imagen, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

## Activa el descuento de puntuación y calcula los puntos a restar tras retroceder a un checkpoint.
func actualizar_valores_hud(posicion_player_z: float) -> void:
	actualizar_valores = true
	valor_a_restar = clamp(valor_a_restar, (-int(Game.posicion_checkpoint.z))*10, (-int(player.position.z))*10 - (-int(Game.posicion_checkpoint.z))*10)

## Verifica si el checkpoint alcanzado es nuevo en esta partida y dispara la animación de bandera.
func mostrar_checkpoints() -> void:
	await get_tree().process_frame
	var z_actual: int = int(Game.posicion_checkpoint.z)
	#print("El z_actual: ", z_actual)
	if z_actual in checkpoints_mostrados:
		#print("Lista de checkpoints en el return: ", checkpoints_mostrados)
		return
	checkpoints_mostrados.append(z_actual)
	mostrar_flag()
	#print("Lista de checkpoints tras mostrar la flag: ", checkpoints_mostrados)

## Reproduce el sonido de checkpoint y anima la bandera indicadora en pantalla durante 5.5 segundos.
func mostrar_flag() -> void:
	UiSound.reproducir(checkpoint_sound, "Warnings")
	var tween = create_tween()
	tween.tween_property(checkpoint_flag, "modulate:a", 1.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.set_loops()
	tween.tween_property(checkpoint_flag, "scale", Vector2(1.5, 1.5), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(checkpoint_flag, "scale", Vector2(1.0, 1.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	await get_tree().create_timer(5.5).timeout
	tween.kill()
	var tween_2 = create_tween()
	tween_2.tween_property(checkpoint_flag, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

## Actualiza el contador de choques en el HUD y ejecuta un parpadeo de opacidad.
func efecto_contador() -> void:
	contador_choques.text = str(Game.cantidad_de_choques)
	var tween = create_tween()
	tween.tween_property(contador_choques, "modulate:a", 0.5, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	var tween_2 = create_tween()
	tween_2.tween_property(contador_choques, "modulate:a", 1.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

extends CanvasLayer

@onready var reiniciar: Button = $VBoxContainer/Reiniciar
@onready var volver: Button = $VBoxContainer/Volver
@onready var timer: Timer = $"../Timer"
@onready var titulo_fin: Label = %TituloFin
@onready var player: CharacterBody3D = $"../Player"
@onready var datos: Label = %Datos
@onready var pause_menu: CanvasLayer = $"../PauseMenu"
@onready var v_box_container: VBoxContainer = $VBoxContainer

const DESAFIO_PUNTAJE = preload("uid://1ryeuubk3sm3")
const DESAFIO_25_SALTOS = preload("uid://b0qenc2ui211j")
const DESAFIO_COMPLETAR_NIVEL = preload("uid://c70dw2cg7ksw3")
const DESAFIO_COMPLETAR_UN_INTENTO = preload("uid://ma28mmja3x6l")
const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
const DESAFIO_OBTEN_TODAS_MONEDAS = preload("uid://dwyaca4hrasm5")
const DESAFIO_LEYENDA_PUNTOS = preload("uid://8j0s82mix5h4")
const DESAFIO_TODOS_NIVELES = preload("uid://y14mj1xj2s8j")
const DESAFIO_100_PUNTOS = preload("uid://dlkd4j8kbydof")

var perdio_jugador: bool

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const perder_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_defeated.wav")
const ganar_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_level_complete.wav")

## Oculta la pantalla de fin de partida y conecta el fin del temporizador con la victoria por tiempo.
func _ready() -> void:
	hide()
	timer.timeout.connect(finalizar_partida.bind(false))

## Define el encabezado y sonido según victoria o derrota, desactiva el menú de pausa
## y dispara el procesamiento y despliegue de resultados.
func finalizar_partida(es_derrota: bool = false) -> void:
	perdio_jugador = es_derrota
	if es_derrota:
		titulo_fin.text = "Fin del juego"
	else:
		titulo_fin.text = "Se acabó el tiempo, ¡muy bien!"
		UiSound.reproducir(ganar_sound)
	pause_menu.set_process_input(false)
	toggle_pause()

## Calcula la puntuación, actualiza monedas y progreso de desafíos del usuario,
## exporta las métricas biométricas de la sesión a disco, pausa el árbol de escenas
## y anima la aparición de los controles de fin de juego.
func toggle_pause() -> void:
	var user: Game.UserData = Game.get_current_user()
	var puntuacion_obtenida: int = player.monedas_recolectadas*10 + (-int(player.position.z))*10
	
	if not perdio_jugador:
		user.add_progreso(DESAFIO_PUNTAJE.id, puntuacion_obtenida, DESAFIO_PUNTAJE.max_valor)
		user.add_progreso(DESAFIO_100_PUNTOS.id, puntuacion_obtenida, DESAFIO_100_PUNTOS.max_valor)
		user.puntuacion_total += puntuacion_obtenida
		if user.mejor_puntuacion < puntuacion_obtenida:
			user.mejor_puntuacion = puntuacion_obtenida
		user.add_progreso(DESAFIO_COMPLETAR_NIVEL.id)
		user.add_progreso(DESAFIO_25_SALTOS.id, clamp(player.saltos, 0, DESAFIO_25_SALTOS.max_valor), DESAFIO_25_SALTOS.max_valor)
		user.add_progreso(DESAFIO_OBTEN_TODAS_MONEDAS.id, clamp(player.monedas_recolectadas, 0, DESAFIO_OBTEN_TODAS_MONEDAS.max_valor), DESAFIO_OBTEN_TODAS_MONEDAS.max_valor)
		user.add_progreso(DESAFIO_LEYENDA_PUNTOS.id, puntuacion_obtenida, DESAFIO_LEYENDA_PUNTOS.max_valor)
		user.monedas += player.monedas_recolectadas
		datos.text = "Monedas obtenidas: %d \n Puntuación obtenida: %d" % [player.monedas_recolectadas, puntuacion_obtenida]
		Game.save_game()
	else:
		user.monedas += (player.monedas_recolectadas)/2
		datos.text = "Monedas obtenidas: %d \n Puntuación obtenida: %d" % [(player.monedas_recolectadas)/2, 0]
		Game.save_game()
	
	user.partidas_totales += 1
	Game.save_game()
	Game.arreglo_de_grados.assign(player.grados_totales_obtenidos)
	Game.arreglo_de_rotaciones.assign(player.rotaciones_totales_obtenidas)
	Game.arreglo_grados_rotaciones_left.assign(player.rotaciones_totales_obtenidas_izquierda)
	Game.arreglo_grados_rotaciones_right.assign(player.rotaciones_totales_obtenidas_derecha)
	var sesion := Game.SesionData.new()
	sesion.fecha = int(Time.get_unix_time_from_system())
	sesion.nivel = Game.nivel_escogido
	sesion.grados_brazo = Game.arreglo_de_grados.duplicate()
	sesion.rotaciones_brazo = Game.arreglo_de_rotaciones.duplicate()
	sesion.rotaciones_grado_der = Game.arreglo_grados_rotaciones_right.duplicate()
	sesion.rotaciones_grado_izq = Game.arreglo_grados_rotaciones_left.duplicate()
	Game.guardar_datos_usuario(user.id, sesion.to_dicc())
	player.grados_totales_obtenidos.clear()
	player.rotaciones_totales_obtenidas.clear()
	player.rotaciones_totales_obtenidas_izquierda.clear()
	player.rotaciones_totales_obtenidas_derecha.clear()
	
	await get_tree().process_frame
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	var tween = create_tween()
	tween.tween_property(v_box_container, "modulate:a", 1.0, 1.0)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	if pausar:
		reiniciar.grab_focus()

## Incrementa el contador de reintentos, reanuda el juego y recarga la escena del pasillo infinito.
func _on_reiniciar_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.reintentos_jugador += 1
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

## Reanuda el árbol de escenas y vuelve al menú principal.
func _on_volver_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Reanuda el árbol de escenas y abre la vista de gráficos con los resultados de la sesión recién jugada.
func _on_estadísticas_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/graficos_estadisticas.tscn")

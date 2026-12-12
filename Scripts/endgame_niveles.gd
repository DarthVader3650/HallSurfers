extends CanvasLayer

@onready var control: Control = $Control
@onready var volver_checkpoint: Button = %VolverCheckpoint
@onready var reiniciar_nivel: Button = %ReiniciarNivel
@onready var volver_nivel: Button = %VolverNivel
@onready var titulo_endgame: Label = %TituloEndgame
@onready var player: CharacterBody3D = $"../Player"
@onready var pause_menu: CanvasLayer = $"../PauseMenu"
@onready var monedas_obtenidas: Label = %MonedasObtenidas
@onready var intentos_realizados: Label = %IntentosRealizados

const DESAFIO_PUNTAJE = preload("uid://1ryeuubk3sm3")
const DESAFIO_25_SALTOS = preload("uid://b0qenc2ui211j")
const DESAFIO_COMPLETAR_NIVEL = preload("uid://c70dw2cg7ksw3")
const DESAFIO_COMPLETAR_UN_INTENTO = preload("uid://ma28mmja3x6l")
const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
const DESAFIO_OBTEN_TODAS_MONEDAS = preload("uid://dwyaca4hrasm5")
const DESAFIO_LEYENDA_PUNTOS = preload("uid://8j0s82mix5h4")
const DESAFIO_TODOS_NIVELES = preload("uid://y14mj1xj2s8j")
const DESAFIO_100_PUNTOS = preload("uid://dlkd4j8kbydof")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")

var perdio_jugador: bool
var actualizar_puntuacion: bool
var valor_a_restar: int

## Reinicia las variables de ajuste por checkpoint y oculta la interfaz al iniciar.
func _ready() -> void:
	actualizar_puntuacion = false
	valor_a_restar = 0
	hide()

## Calcula la suma total de los elementos numéricos contenidos en un arreglo.
func sumar_arreglo(arreglo: Array) -> float:
	var total = 0.0
	for elemento in arreglo:
		total += elemento
	return total

## Configura el título de cierre según victoria o derrota, bloquea el menú de pausa
## y muestra el resumen de fin de nivel.
func finalizar_partida(es_derrota: bool = false) -> void:
	perdio_jugador = es_derrota
	if es_derrota:
		titulo_endgame.text = "Fin del juego"
	else:
		titulo_endgame.text = "¡Nivel completado!"
	pause_menu.set_process_input(false)
	toggle_pause()

## Procesa el puntaje (aplicando descuentos por checkpoint si corresponde), actualiza logros
## y niveles completados, guarda las telemetrías de la sesión, habilita o deshabilita
## el botón de checkpoint según los choques restantes y pausa la escena.
func toggle_pause() -> void:
	var user: Game.UserData = Game.get_current_user()
	var puntuacion_obtenida: int
	
	if actualizar_puntuacion:
		puntuacion_obtenida = player.monedas_recolectadas*10 + (-int(player.position.z))*10 - valor_a_restar
	else:
		puntuacion_obtenida = player.monedas_recolectadas*10 + (-int(player.position.z))*10
		
	if not perdio_jugador:
		if user.niveles_completados.count(Game.nivel_escogido) == 0:
			user.niveles_completados.append(Game.nivel_escogido)
		monedas_obtenidas.text = "Monedas obtenidas: " + str(player.monedas_recolectadas)
		user.add_progreso(DESAFIO_PUNTAJE.id, puntuacion_obtenida, DESAFIO_PUNTAJE.max_valor)
		user.add_progreso(DESAFIO_100_PUNTOS.id, puntuacion_obtenida, DESAFIO_100_PUNTOS.max_valor)
		user.puntuacion_total += puntuacion_obtenida
		if user.mejor_puntuacion < puntuacion_obtenida:
			user.mejor_puntuacion = puntuacion_obtenida
		user.add_progreso(DESAFIO_COMPLETAR_NIVEL.id)
		user.add_progreso(DESAFIO_25_SALTOS.id, clamp(player.saltos, 0, DESAFIO_25_SALTOS.max_valor), DESAFIO_25_SALTOS.max_valor)
		user.add_progreso(DESAFIO_OBTEN_TODAS_MONEDAS.id, clamp(player.monedas_recolectadas, 0, DESAFIO_OBTEN_TODAS_MONEDAS.max_valor), DESAFIO_OBTEN_TODAS_MONEDAS.max_valor)
		user.add_progreso(DESAFIO_TODOS_NIVELES.id, user.niveles_completados.size(), DESAFIO_TODOS_NIVELES.max_valor)
		if Game.reintentos_jugador == 1:
			user.add_progreso(DESAFIO_COMPLETAR_UN_INTENTO.id, clamp(Game.reintentos_jugador, 0, DESAFIO_COMPLETAR_UN_INTENTO.max_valor), DESAFIO_COMPLETAR_UN_INTENTO.max_valor)
		user.add_progreso(DESAFIO_LEYENDA_PUNTOS.id, puntuacion_obtenida, DESAFIO_LEYENDA_PUNTOS.max_valor)
		user.monedas += player.monedas_recolectadas
		user.partidas_totales += 1
		Game.save_game()
	else:
		var monedas_recolectadas_juego_fallido: int = int(player.monedas_recolectadas/2)
		user.monedas += monedas_recolectadas_juego_fallido
		user.partidas_totales += 1
		Game.save_game()
		monedas_obtenidas.text = "Monedas obtenidas: " + str(monedas_recolectadas_juego_fallido)
		
	intentos_realizados.text = "Intentos realizados: " + str(Game.reintentos_jugador)
	
	#print("Puntuación obtenida en este recorrido: ", puntuacion_obtenida)
	#print("Saltos totales: ", player.saltos)
	#print("Dashes totales: ", player.esquives)
	var suma_grados = sumar_arreglo(player.grados_totales_obtenidos)
	#print("Grado promedio: ", snapped(suma_grados/player.grados_totales_obtenidos.size(), 0.01))
	Game.arreglo_de_grados.assign(player.grados_totales_obtenidos)
	Game.arreglo_de_rotaciones.assign(player.rotaciones_totales_obtenidas)
	Game.arreglo_grados_rotaciones_left.assign(player.rotaciones_totales_obtenidas_izquierda)
	Game.arreglo_grados_rotaciones_right.assign(player.rotaciones_totales_obtenidas_derecha)
	#print("Grados obtenidos: ", Game.arreglo_de_grados)
	#print("Rotaciones obtenidas: ", Game.arreglo_de_rotaciones)
	#print("Partidas hasta ahora: ", user.partidas_totales)
	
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
	
	if Game.cantidad_de_choques == Game.numero_intentos:
		#print("No se puede volver a un checkpoint, lo siento")
		volver_checkpoint.visible = false
		volver_checkpoint.disabled = true
		reiniciar_nivel.grab_focus()
	else:
		volver_checkpoint.grab_focus()
		
	get_tree().paused = true
	visible = true
	var tween = create_tween()
	tween.tween_property(control, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	#print("Reintentos hasta pasar el nivel: " + str(Game.reintentos_jugador))

## Incrementa el contador de reintentos y recarga el nivel actual desde el principio.
func _on_reiniciar_nivel_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.reintentos_jugador += 1
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().reload_current_scene()
	
## Reanuda el juego y vuelve a la pantalla de selección de modo/nivel.
func _on_volver_nivel_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

## Reanuda el juego y navega hacia la vista de gráficos estadísticos de la sesión.
func _on_estadísticas_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	pause_menu.set_process_input(true)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/graficos_estadisticas.tscn")

## Reposiciona suavemente al jugador en el último checkpoint guardado, reinicia las monedas
## del tramo, emite señales para restaurar obstáculos y HUD, y reanuda la partida.
func _on_volver_checkpoint_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	#print("Puntuación en ese punto: ", (-int(player.position.z))*10)
	#print("Puntuación del checkpoint en ese punto: ", (-int(Game.posicion_checkpoint.z))*10)
	#print("Puntuación que se restará: ", clamp(valor_a_restar, (-int(Game.posicion_checkpoint.z))*10, (-int(player.position.z))*10 - (-int(Game.posicion_checkpoint.z))*10))
	
	actualizar_puntuacion = true
	valor_a_restar = clamp(valor_a_restar, (-int(Game.posicion_checkpoint.z))*10, (-int(player.position.z))*10 - (-int(Game.posicion_checkpoint.z))*10)
	Game.reintentos_jugador += 1
	#player.position = Game.posicion_checkpoint
	player.monedas_recolectadas = 0
	GlobalSignal.reiniciar_en_checkpoint.emit()
	GlobalSignal.reiniciar_valores_hud.emit(player.position.z)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(control, "modulate:a", 0.0, 2.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(player, "position", Vector3(player.position.x, Game.posicion_checkpoint.y, Game.posicion_checkpoint.z + 1), 2.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	#player.position = Game.posicion_checkpoint
	await tween.finished
	
	visible = false
	pause_menu.set_process_input(true)
	get_tree().paused = false

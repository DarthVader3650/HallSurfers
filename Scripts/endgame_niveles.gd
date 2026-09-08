extends CanvasLayer

@onready var reiniciar_nivel: Button = %ReiniciarNivel
@onready var volver_nivel: Button = %VolverNivel
@onready var titulo_endgame: Label = %TituloEndgame
@onready var player: CharacterBody3D = $"../Player"

const DESAFIO_PUNTAJE = preload("uid://1ryeuubk3sm3")
const DESAFIO_25_SALTOS = preload("uid://b0qenc2ui211j")
const DESAFIO_COMPLETAR_NIVEL = preload("uid://c70dw2cg7ksw3")
const DESAFIO_COMPLETAR_UN_INTENTO = preload("uid://ma28mmja3x6l")
const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
const DESAFIO_OBTEN_TODAS_MONEDAS = preload("uid://dwyaca4hrasm5")
const DESAFIO_SIN_POTENCIADORES = preload("uid://8j0s82mix5h4")
const DESAFIO_TODOS_NIVELES = preload("uid://y14mj1xj2s8j")
const DESAFIO_100_PUNTOS = preload("uid://dlkd4j8kbydof")

var perdio_jugador: bool
var tiempo_juego: float = 0.0

func _ready() -> void:
	hide()

#func _process(delta: float) -> void:
	#if not perdio_jugador:
		#tiempo_juego += delta

func finalizar_partida(es_derrota: bool = false) -> void:
	perdio_jugador = es_derrota
	if es_derrota:
		titulo_endgame.text = "Fin del juego"
	else:
		titulo_endgame.text = "¡Nivel completado!"
	toggle_pause()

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
		user.monedas += player.monedas_recolectadas
		Game.save_game()
	await get_tree().create_timer(0.1).timeout
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	if pausar:
		reiniciar_nivel.grab_focus()

func _on_reiniciar_nivel_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/nivel_uno.tscn")
	
func _on_volver_nivel_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

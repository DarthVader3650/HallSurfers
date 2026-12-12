extends Node3D

@export var suelos: PackedScene
@export var monedas: PackedScene
@export var seccion_nivel_dos: PackedScene
@export var seccion_final_nivel_dos: PackedScene

@onready var suelo: StaticBody3D = $Suelo
@onready var player: CharacterBody3D = $Player
@onready var grid_map: GridMap = $GridMap
@onready var endgame_niveles: CanvasLayer = $EndgameNiveles
@onready var control_tiempo: Control = $ControlTiempo

# Distancia de la primera seccion: 560 m
# Distancia de la segunda seccion: 710 m

var carriles: Array[int] = [-3, 0, 3]
var cantidad_choques: int = 0

var spawn_distance: float = 70.0
var final_suelo: float = 0.0
var posicion_spawn: float = -30.0

var posicion_obstaculo_inicial: int = -70
var posicion_obstaculo_final: int = -140

var posicion_monedas_inicial: int = -4
var posicion_monedas_final: int = -70

var cantidad_secciones: int = 0
var fin_del_nivel: bool = false

const perder_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_defeated.wav")
const ganar_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_level_complete.wav")

## Reinicia los contadores globales de partida, conecta las señales de checkpoints
## y fin de nivel, espera la cuenta regresiva y genera los obstáculos y monedas iniciales.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2024-12-26.ogg"))
	Game.cantidad_de_choques = 0
	Game.posicion_checkpoint = Vector3(0.0, 1.35, 0.0)
	Game.arreglo_de_grados.assign([])
	Game.arreglo_de_rotaciones.assign([])
	Game.carriles_juego.assign(carriles)
	GlobalSignal.llego_a_checkpoint.connect(actualizar_posicion_reinicio)
	GlobalSignal.nivel_completado.connect(recibir_nivel_completado)
	GlobalSignal.nivel_fallido.connect(recibir_nivel_fallido)
	GlobalSignal.reiniciar_en_checkpoint.connect(activar_fisicas)
	await GlobalSignal.cuenta_regresiva_terminada
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(Game.carriles_juego.pick_random(), 0, randi_range(-8, -70))
		grid_map.set_cell_item(cell, 4)
	final_suelo = 3 * suelo.position.z
	spawn_monedas()

## Supervisa el avance del jugador en el eje Z para instanciar continuamente tramos de pista,
## obstáculos y monedas, e intercala las secciones prediseñadas del Nivel 2 al alcanzar
## los hitos de distancia (-210 m y -640 m).
func _physics_process(delta: float) -> void:
	if not fin_del_nivel:
		if player.position.z <= posicion_spawn:
			spawn_suelo()
			spawn_obstaculos()
			spawn_monedas()
		elif player.position.z < -210 and (cantidad_secciones < 1):
			spawn_seccion(seccion_nivel_dos)
		elif player.position.z < -640 and (cantidad_secciones < 2):
			spawn_seccion(seccion_final_nivel_dos)
			fin_del_nivel = true

## Reproduce el sonido de victoria, detiene la lógica del nivel y abre la pantalla de cierre exitosa.
func recibir_nivel_completado() -> void:
	UiSound.reproducir(ganar_sound)
	set_physics_process(false)
	endgame_niveles.finalizar_partida(false)

## Reproduce el sonido de derrota, detiene la lógica del nivel y abre la pantalla de cierre fallida.
func recibir_nivel_fallido() -> void:
	UiSound.reproducir(perder_sound)
	set_physics_process(false)
	endgame_niveles.finalizar_partida(true)

## Instancia una sección prediseñada del nivel y desplaza hacia adelante todos los cursores
## de generación procedural (suelo, obstáculos y monedas) para evitar superposiciones.
func spawn_seccion(seccion: PackedScene) -> void:
	var seccion_uno = seccion.instantiate()
	seccion_uno.position.z = posicion_spawn - 40
	add_child(seccion_uno)
	final_suelo -= 520
	posicion_spawn -= 520
	posicion_monedas_inicial -= 540
	posicion_monedas_final -= 540
	posicion_obstaculo_inicial -= 540
	posicion_obstaculo_final -= 540
	cantidad_secciones += 1

## Instancia un nuevo segmento de suelo al final de la pista y actualiza los umbrales de avance.
func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance

## Coloca aleatoriamente la cantidad configurada de obstáculos en el GridMap dentro del tramo activo.
func spawn_obstaculos() -> void:
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(Game.carriles_juego.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, 4)
	posicion_obstaculo_inicial = posicion_obstaculo_final
	posicion_obstaculo_final += -70

## Genera monedas individuales o en hileras de tres dentro del tramo activo, verificando
## mediante un diccionario de celdas ocupadas que no se superpongan con obstáculos ni otras monedas.
func spawn_monedas() -> void:
	var fila_o_no: Array[String] = ["si", "no"]
	var celdas_ocupadas: Dictionary = {}
	for cell in grid_map.get_used_cells():
		celdas_ocupadas[Vector3i(cell.x, 1, cell.z)] = true
	var rango_z: Array = range(posicion_monedas_final, posicion_monedas_inicial)
	if rango_z.is_empty():
		return
		
	for i in range(8):
		var eleccion = fila_o_no.pick_random()
		var carril: int = carriles.pick_random()
		var z_base: int = rango_z.pick_random()
		if celdas_ocupadas.has(Vector3i(carril, 1, z_base)):
			continue
		var moneda = monedas.instantiate()
		moneda.position = Vector3(carril, 1, z_base)
		add_child(moneda)
		celdas_ocupadas[Vector3i(carril, 1, z_base)] = true
		
		if eleccion == "si":
			var celda_2 = Vector3i(carril, 1, z_base - 1)
			var celda_3 = Vector3i(carril, 1, z_base - 2)
			var celda_4 = Vector3i(carril, 1, z_base - 3)
			if not celdas_ocupadas.has(celda_2) and not celdas_ocupadas.has(celda_3) and not celdas_ocupadas.has(celda_4):
				var moneda_2 = monedas.instantiate()
				moneda_2.position = Vector3(carril, 1, z_base - 1)
				add_child(moneda_2)
				celdas_ocupadas[celda_2] = true
				var moneda_3 = monedas.instantiate()
				moneda_3.position = Vector3(carril, 1, z_base - 2)
				add_child(moneda_3)
				celdas_ocupadas[celda_3] = true
	posicion_monedas_inicial = posicion_monedas_final
	posicion_monedas_final += -70

## Guarda la posición actual del jugador como el nuevo punto de control activo.
func actualizar_posicion_reinicio() -> void:
	Game.posicion_checkpoint = player.position

## Reactiva el ciclo `_physics_process` del nivel tras reaparecer en un checkpoint.
func activar_fisicas() -> void:
	set_physics_process(true)

extends Node3D

@onready var grid_map: GridMap = $GridMap
@onready var player: CharacterBody3D = $Player
@onready var suelo: StaticBody3D = $Suelo
@onready var timer: Timer = $Timer
@onready var endgame: CanvasLayer = $Endgame

@export var suelos: PackedScene
@export var monedas: PackedScene

var carriles: Array[int] = [-3, 0, 3]

var spawn_distance: float = 70.0
var final_suelo: float = 0.0
var posicion_spawn: float = -30.0

var posicion_obstaculo_inicial: int = -70
var posicion_obstaculo_final: int = -140

var posicion_monedas_inicial: int = -4
var posicion_monedas_final: int = -70

const perder_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_defeated.wav")
const ganar_sound = preload("res://Audio/SoundEffects/Gameplay/steel_drums_level_complete.wav")

## Configura la música de partida, reinicia los registros globales, ajusta la duración
## del temporizador según `Game.tiempo_sesion`, espera la cuenta regresiva e inicializa
## los primeros obstáculos y monedas del pasillo infinito.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Week 21 - Freefall WHAT A VIEW.ogg"))
	Game.cantidad_de_choques = 0
	Game.arreglo_de_grados.assign([])
	Game.arreglo_de_rotaciones.assign([])
	Game.carriles_juego.assign(carriles)
	GlobalSignal.nivel_fallido.connect(recibir_nivel_fallido)
	timer.wait_time = Game.tiempo_sesion
	await GlobalSignal.cuenta_regresiva_terminada
	timer.start()
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(-8, -70))
		grid_map.set_cell_item(cell, 4)
	final_suelo = 3 * suelo.position.z
	spawn_monedas()

## Genera dinámicamente nuevos tramos de suelo, obstáculos y monedas a medida que
## el jugador avanza a lo largo del eje -Z.
func _physics_process(delta: float) -> void:
	if player.position.z <= posicion_spawn:
		spawn_suelo()
		spawn_obstaculos()
		spawn_monedas()

## Reproduce el sonido de derrota, detiene el bucle de física y despliega la pantalla de fin de juego.
func recibir_nivel_fallido() -> void:
	UiSound.reproducir(perder_sound)
	set_physics_process(false)
	endgame.finalizar_partida(true)

## Instancia un nuevo segmento de pista al final del recorrido y actualiza los umbrales de generación.
func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance
	#print("Hola mundo")

## Coloca aleatoriamente en el GridMap la cantidad configurada de obstáculos (tipos 3 o 4)
## dentro del tramo actual y avanza los límites Z para el siguiente bloque.
func spawn_obstaculos() -> void:
	var obstaculos_a_elegir := [3,4]
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(carriles.pick_random(), 1, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, obstaculos_a_elegir.pick_random())
	posicion_obstaculo_inicial = posicion_obstaculo_final
	posicion_obstaculo_final += -70

## Genera monedas individuales o en hileras de tres dentro del tramo activo, verificando
## mediante un diccionario de celdas ocupadas que no coincidan con obstáculos u otras monedas.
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

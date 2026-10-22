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
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(-5, -70))
		grid_map.set_cell_item(cell, 4)
	final_suelo = 3 * suelo.position.z
	spawn_monedas()

func _physics_process(delta: float) -> void:
	if player.position.z <= posicion_spawn:
		spawn_suelo()
		spawn_obstaculos()
		spawn_monedas()
	
func recibir_nivel_fallido() -> void:
	UiSound.reproducir(perder_sound)
	set_physics_process(false)
	endgame.finalizar_partida(true)

func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance
	#print("Hola mundo")
	
func spawn_obstaculos() -> void:
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, 4)
	posicion_obstaculo_inicial = posicion_obstaculo_final
	posicion_obstaculo_final += -70
	#print("posicion inicial de los obstaculo: ", posicion_obstaculo_inicial)
	#print("posicion final de los obstaculos: ", posicion_obstaculo_final)

func spawn_monedas() -> void:
	var used_cells: Array[Vector3i] = grid_map.get_used_cells()
	var used_cells_z: Array[int]
	for i in used_cells.size():
		var cell = used_cells[i][2]
		used_cells_z.append(cell)
		used_cells_z.append(cell + 1)
		used_cells_z.append(cell - 1)
	#print(used_cells_z)
	var posicion_z_libre: Array = range(posicion_monedas_final, posicion_monedas_inicial).filter(func(numero: int) -> bool:
			return numero not in used_cells_z)
	#print(posicion_z_libre)
	for i in range(0,10):
		var moneda = monedas.instantiate()
		moneda.position = Vector3i(carriles.pick_random(), 1, posicion_z_libre.pick_random())
		add_child(moneda)
	posicion_monedas_inicial = posicion_monedas_final
	posicion_monedas_final += -70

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

func _ready() -> void:
	Game.posicion_checkpoint = Vector3(0.0, 1.35, 0.0)
	Game.arreglo_de_grados.assign([])
	Game.arreglo_de_rotaciones.assign([])
	Game.carriles_juego.assign(carriles)
	GlobalSignal.llego_a_checkpoint.connect(actualizar_posicion_reinicio)
	GlobalSignal.nivel_completado.connect(recibir_nivel_completado)
	GlobalSignal.nivel_fallido.connect(recibir_nivel_fallido)
	GlobalSignal.reiniciar_en_checkpoint.connect(activar_fisicas)
	Game.reintentos_jugador = 1
	await GlobalSignal.cuenta_regresiva_terminada
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(Game.carriles_juego.pick_random(), 0, randi_range(-5, -70))
		grid_map.set_cell_item(cell, 4)
	final_suelo = 3 * suelo.position.z
	spawn_monedas()

func _physics_process(delta: float) -> void:
	if not fin_del_nivel:
		if player.position.z <= posicion_spawn:
			spawn_suelo()
			spawn_obstaculos()
			spawn_monedas()
			print(posicion_spawn)
			print(final_suelo)
		elif player.position.z < -210 and (cantidad_secciones < 1):
			spawn_seccion(seccion_nivel_dos)
			print(posicion_spawn)
			print(final_suelo)
		elif player.position.z < -640 and (cantidad_secciones < 2):
			spawn_seccion(seccion_final_nivel_dos)
			fin_del_nivel = true
			print(posicion_spawn)
			print(final_suelo)

func recibir_nivel_completado() -> void:
	set_physics_process(false)
	endgame_niveles.finalizar_partida(false)
	
func recibir_nivel_fallido() -> void:
	set_physics_process(false)
	endgame_niveles.finalizar_partida(true)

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
	
func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance
	
func spawn_obstaculos() -> void:
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(Game.carriles_juego.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, 4)
	posicion_obstaculo_inicial = posicion_obstaculo_final
	posicion_obstaculo_final += -70

func spawn_monedas() -> void:
	var used_cells: Array[Vector3i] = grid_map.get_used_cells()
	var used_cells_z: Array[int]
	for i in used_cells.size():
		var cell = used_cells[i][2]
		used_cells_z.append(cell)
		used_cells_z.append(cell + 1)
		used_cells_z.append(cell - 1)
	var posicion_z_libre: Array = range(posicion_monedas_final, posicion_monedas_inicial).filter(func(numero: int) -> bool:
			return numero not in used_cells_z)
	for i in range(0,10):
		var moneda = monedas.instantiate()
		moneda.position = Vector3i(Game.carriles_juego.pick_random(), 1, posicion_z_libre.pick_random())
		add_child(moneda)
	posicion_monedas_inicial = posicion_monedas_final
	posicion_monedas_final += -70

func _on_area_choque_body_entered(body: Node3D) -> void:
	if body is GridMap or body is StaticBody3D:
		cantidad_choques += 1
		if cantidad_choques == Game.numero_intentos:
			endgame_niveles.finalizar_partida(true)
		print(cantidad_choques)

func actualizar_posicion_reinicio() -> void:
	Game.posicion_checkpoint = player.position

func activar_fisicas() -> void:
	set_physics_process(true)

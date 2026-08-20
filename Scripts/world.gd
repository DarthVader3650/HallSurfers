# @tool
extends Node3D

# @export_tool_button("Generar Cubos") var hello_action: Callable = hello

@onready var grid_map: GridMap = $GridMap
@onready var player: CharacterBody3D = $Player
@onready var suelo: StaticBody3D = $Suelo

@export var suelos: PackedScene
@export var monedas: PackedScene

var carriles: Array[int] = [-3, 0, 3]

var spawn_distance: float = 70.0
var final_suelo: float = 0.0
var posicion_spawn: float = -30.0

var posicion_obstaculo_inicial: int = -70
var posicion_obstaculo_final: int = -140

func _ready() -> void:
	for i in 10:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(-5, -70))
		grid_map.set_cell_item(cell, 4)
	final_suelo = 3 * suelo.position.z
	spawn_monedas()

func _physics_process(delta: float) -> void:
	if player.position.z <= posicion_spawn:
		spawn_suelo()
		spawn_obstaculos()

func hello() -> void:
	var used_cells: Array[Vector3i] = grid_map.get_used_cells()
	for cell: Vector3i in used_cells:
		if cell.y == 0:
			grid_map.set_cell_item(cell, -1)

	for i in 10:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, 4)

func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance
	print("Hola mundo")
	
func spawn_obstaculos() -> void:
	for i in 10:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
		grid_map.set_cell_item(cell, 4)
	posicion_obstaculo_inicial = posicion_obstaculo_final
	posicion_obstaculo_final += -70
	print("posicion inicial de los obstaculo: ", posicion_obstaculo_inicial)
	print("posicion final de los obstaculos: ", posicion_obstaculo_final)

func spawn_monedas() -> void:
	var used_cells: Array[Vector3i] = grid_map.get_used_cells()
	var used_cells_z: Array[int]
	for i in used_cells.size():
		used_cells_z.append(used_cells[i][2])
	print(used_cells_z)
	var posicion_z_libre: Array = range(-70, -4).filter(func(numero: int) -> bool:
			return numero not in used_cells_z)
	print(posicion_z_libre)
	for i in range(0,10):
		var moneda = monedas.instantiate()
		moneda.position = Vector3i(carriles.pick_random(), 1, posicion_z_libre.pick_random())
		add_child(moneda)
		

	

extends Node3D

@onready var suelo: StaticBody3D = $Suelo
@onready var player: CharacterBody3D = $Player
@onready var grid_map: GridMap = $GridMap

@export var suelos: PackedScene
@export var monedas: PackedScene
@export var seccion_nivel_uno: PackedScene

var carriles: Array[int] = [-3, 0, 3]
var cantidad_choques: int = 0

var spawn_distance: float = 70.0
var final_suelo: float = 0.0
var posicion_spawn: float = -30.0

var posicion_obstaculo_inicial: int = -70
var posicion_obstaculo_final: int = -140

var posicion_monedas_inicial: int = -4
var posicion_monedas_final: int = -70

var respawn_seccion: bool = false

func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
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
	elif player.position.z < -210 and not respawn_seccion:
		spawn_seccion()
		
func spawn_seccion() -> void:
	var seccion_uno = seccion_nivel_uno.instantiate()
	seccion_uno.position.z = posicion_spawn - 40
	add_child(seccion_uno)
	final_suelo -= 260
	posicion_spawn -= 260
	posicion_monedas_inicial -= 280
	posicion_monedas_final -= 280
	posicion_obstaculo_inicial -= 280
	posicion_obstaculo_final -= 280
	respawn_seccion = true
	print("Posición final del suelo:" + str(final_suelo))
	print("Posición de respawn del suelo:" + str(posicion_spawn))
	print("Monedas inicio y final: " + str(posicion_monedas_inicial) + "," + str(posicion_monedas_final))
	print("Obstáculos inicio y final: " + str(posicion_obstaculo_inicial) + "," + str(posicion_obstaculo_final))
	print("------------------------------------------------------")

func spawn_suelo() -> void:
	var nuevo_suelo = suelos.instantiate()
	nuevo_suelo.position.z = final_suelo
	add_child(nuevo_suelo)
	final_suelo -= spawn_distance
	posicion_spawn -= spawn_distance
	print("Posición final del suelo:" + str(final_suelo))
	print("Posición de respawn del suelo:" + str(posicion_spawn))
	print("Monedas inicio y final: " + str(posicion_monedas_inicial) + "," + str(posicion_monedas_final))
	print("Obstáculos inicio y final: " + str(posicion_obstaculo_inicial) + "," + str(posicion_obstaculo_final))
	print("------------------------------------------------------")
	
func spawn_obstaculos() -> void:
	for i in Game.cantidad_obstaculos:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(posicion_obstaculo_inicial, posicion_obstaculo_final))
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
		moneda.position = Vector3i(carriles.pick_random(), 1, posicion_z_libre.pick_random())
		add_child(moneda)
	posicion_monedas_inicial = posicion_monedas_final
	posicion_monedas_final += -70
	
func _on_area_choque_body_entered(body: Node3D) -> void:
	if body is GridMap:
		cantidad_choques += 1
		if cantidad_choques == Game.numero_intentos:
			pass
	print(cantidad_choques)

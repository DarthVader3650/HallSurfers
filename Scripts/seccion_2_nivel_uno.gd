extends Node3D

@export var monedas: PackedScene

@onready var grid_map: GridMap = $GridMap
@onready var tren_3d: VehicleBody3D = $Tren3D
@onready var tren_3d_2: VehicleBody3D = $Tren3D2
@onready var tren_3d_3: VehicleBody3D = $Tren3D3
@onready var tren_3d_4: VehicleBody3D = $Tren3D4
@onready var tren_3d_5: VehicleBody3D = $Tren3D5
@onready var inicio_seccion: Marker3D = %InicioSeccion
@onready var fin_seccion: Area3D = %FinSeccion
@onready var seccion_intermedia_1: Marker3D = %SeccionIntermedia1
@onready var seccion_intermedia_2: Marker3D = %SeccionIntermedia2

var tren_3d_original_position
var tren_3d2_original_position
var tren_3d3_original_position
var tren_3d4_original_position
var tren_3d5_original_position

var posicion_partida: int
var posicion_fin: int
var inicio_seccion_altura: int
var fin_seccion_altura: int
var carriles: Array[int] = [-3, 0, 3]

## Almacena las posiciones iniciales de los vehículos, detecta celdas libres en los tres
## sub-tramos de la sección (suelo inicial, plataforma elevada y suelo final) y distribuye monedas.
func _ready() -> void:
	tren_3d_original_position = tren_3d.position
	tren_3d2_original_position = tren_3d_2.position
	tren_3d3_original_position = tren_3d_3.position
	tren_3d4_original_position = tren_3d_4.position
	tren_3d5_original_position = tren_3d_5.position
	posicion_partida = int(inicio_seccion.position.z)
	posicion_fin = int(fin_seccion.position.z)
	inicio_seccion_altura = int(seccion_intermedia_1.position.z)
	fin_seccion_altura = int(seccion_intermedia_2.position.z)
	var espacios_libres_1 = posiciones_libres_suelo(posicion_partida, inicio_seccion_altura, 1)
	var espacios_libres_2 = posiciones_libres_suelo(fin_seccion_altura, posicion_fin, 1)
	var espacios_libres_3 = posiciones_libres_suelo(inicio_seccion_altura, fin_seccion_altura, 7)
	GlobalSignal.reiniciar_en_checkpoint.connect(resetear_autos)
	spawn_monedas(espacios_libres_1)
	spawn_monedas(espacios_libres_2)
	spawn_monedas(espacios_libres_3)

## Instancia 30 monedas seleccionando ubicaciones al azar dentro del arreglo de celdas libres entregado.
func spawn_monedas(posiciones: Array[Vector3i]) -> void:
	for i in range(0,30):
		var moneda = monedas.instantiate()
		moneda.position = posiciones.pick_random()
		add_child(moneda)

## Escanea el GridMap entre las coordenadas Z `fin` e `inicio` a la altura `nivel_suelo`
## y retorna todas las celdas vacías disponibles en los carriles de juego.
func posiciones_libres_suelo(inicio: int, fin: int, nivel_suelo: int) -> Array[Vector3i]:
	var posiciones_libres: Array[Vector3i] = []
	for carril in carriles:
		for z in range(fin, inicio):
			var celda = Vector3i(carril, nivel_suelo, z)
			if grid_map.get_cell_item(celda) == -1:
				posiciones_libres.append(celda)
	return posiciones_libres

## Activa la propulsión del primer tren al entrar el jugador en la primera zona de activación,
## o detiene el vehículo al alcanzar el límite del área.
func _on_primer_area_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		tren_3d.engine_force = 200
	elif body is VehicleBody3D:
		body.engine_force = 0

## Activa simultáneamente la fuerza motriz de los trenes 2 al 5 cuando el jugador entra en la segunda zona.
func _on_segunda_area_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		tren_3d_2.engine_force = 200
		tren_3d_3.engine_force = 200
		tren_3d_4.engine_force = 150
		tren_3d_5.engine_force = 150

## Emite la señal global de nivel completado cuando el jugador cruza la meta final.
func _on_fin_seccion_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.nivel_completado.emit()
		#print("Fin del nivel")

## Emite la señal de fallo si el jugador cae fuera de la plataforma hacia la zona de caída.
func _on_fall_zone_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.nivel_fallido.emit()
	elif body is VehicleBody3D:
		#body.queue_free()
		pass

## Notifica al sistema global que el jugador ha alcanzado el checkpoint de esta sección.
func _on_check_point_1_nivel_uno_seccion_dos_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

## Restaura todos los trenes de la sección a sus posiciones y estados de reposo originales.
func resetear_autos() -> void:
	actualizar_auto(tren_3d, tren_3d_original_position)
	actualizar_auto(tren_3d_2, tren_3d2_original_position)
	actualizar_auto(tren_3d_3, tren_3d3_original_position)
	actualizar_auto(tren_3d_4, tren_3d4_original_position)
	actualizar_auto(tren_3d_5, tren_3d5_original_position)

## Reposiciona un vehículo en su coordenada inicial, detiene su motor y reinicia su rotación.
func actualizar_auto(auto: VehicleBody3D, auto_original_position: Vector3) -> void:
	auto.position = auto_original_position
	auto.engine_force = 0
	auto.rotation = Vector3(0,0,0)

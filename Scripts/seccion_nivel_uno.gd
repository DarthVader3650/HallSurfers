extends Node3D

@export var monedas: PackedScene

@onready var grid_map: GridMap = $GridMap
@onready var inicio_suelo: Marker3D = $InicioSuelo
@onready var fin_suelo: Marker3D = $FinSuelo
@onready var tren_3d: VehicleBody3D = $Tren3D
@onready var tren_3d_2: VehicleBody3D = $Tren3D2
@onready var tren_3d_3: VehicleBody3D = $Tren3D3
@onready var tren_3d_4: VehicleBody3D = $Tren3D4
@onready var tren_3d_5: VehicleBody3D = $Tren3D5

var tren_3d_original_position
var tren_3d2_original_position
var tren_3d3_original_position
var tren_3d4_original_position
var tren_3d5_original_position

var posicion_partida: int
var posicion_fin: int
var carriles: Array[int] = [-3, 0, 3]

## Guarda las posiciones originales de los trenes, identifica celdas libres en el GridMap,
## genera 40 monedas y conecta el reinicio de vehículos ante regreso a checkpoint.
func _ready() -> void:
	tren_3d_original_position = tren_3d.position
	tren_3d2_original_position = tren_3d_2.position
	tren_3d3_original_position = tren_3d_3.position
	tren_3d4_original_position = tren_3d_4.position
	tren_3d5_original_position = tren_3d_5.position
	posicion_partida = int(inicio_suelo.position.z)
	posicion_fin = int(fin_suelo.position.z)
	var espacios_libres = posiciones_libres_suelo(posicion_partida, posicion_fin, 1)
	spawn_monedas(espacios_libres)
	GlobalSignal.reiniciar_en_checkpoint.connect(resetear_autos)
	#print(posiciones_libres_suelo(posicion_partida, posicion_fin, 1))
	#print(posiciones_libres_suelo(posicion_partida, posicion_fin, 5))

## Instancia 40 monedas en ubicaciones elegidas al azar dentro de `posiciones`.
func spawn_monedas(posiciones: Array[Vector3i]) -> void:
	for i in range(0,40):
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

## Activa simultáneamente la potencia motriz de los 5 trenes cuando el jugador entra en el área activadora.
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		tren_3d.ENGINE_POWER = 200
		tren_3d_2.ENGINE_POWER = 200
		tren_3d_3.ENGINE_POWER = 200
		tren_3d_4.ENGINE_POWER = 200
		tren_3d_5.ENGINE_POWER = 200

## Emite la señal global de checkpoint alcanzado al cruzar el área de control del Nivel 1.
func _on_check_point_1_nivel_uno_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

## Restaura los 5 trenes de la sección a sus posiciones y estados de reposo iniciales.
func resetear_autos() -> void:
	actualizar_auto(tren_3d, tren_3d_original_position)
	actualizar_auto(tren_3d_2, tren_3d2_original_position)
	actualizar_auto(tren_3d_3, tren_3d3_original_position)
	actualizar_auto(tren_3d_4, tren_3d4_original_position)
	actualizar_auto(tren_3d_5, tren_3d5_original_position)

## Detiene el motor del vehículo y restablece su posición y rotación originales.
func actualizar_auto(auto: VehicleBody3D, auto_original_position: Vector3) -> void:
	auto.ENGINE_POWER = 0
	auto.position = auto_original_position
	auto.rotation = Vector3(0,0,0)

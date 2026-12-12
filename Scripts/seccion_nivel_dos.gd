extends Node3D

@export var obstaculos_suelo_3: PackedScene
@export var segundos_obstaculos_suelo_3: PackedScene
@export var monedas: PackedScene

@onready var inicio_suelo_3: Marker3D = %InicioSuelo3
@onready var fin_suelo_3: Marker3D = %FinSuelo3
@onready var grid_map: GridMap = $GridMap
@onready var check_point_1_nivel_dos: Area3D = %CheckPoint1NivelDos
@onready var check_point_2_nivel_dos_2: Area3D = %CheckPoint2NivelDos2

var obstaculos_elegibles: Array[PackedScene]

# Emitir una señal de "se tocó el tepe" y que en ese momento se cargue el suelo
# y sus obstáculos movedizos.

#for i in range(0,10):
		#var moneda = monedas.instantiate()
		#moneda.position = Vector3i(Game.carriles_juego.pick_random(), 1, posicion_z_libre.pick_random())
		#add_child(moneda)

## Inicializa el catálogo de obstáculos móviles, restablece los carriles estándar,
## genera los obstáculos oscilantes en el tramo final y distribuye 40 monedas en celdas libres.
func _ready() -> void:
	obstaculos_elegibles = [obstaculos_suelo_3, segundos_obstaculos_suelo_3]
	Game.carriles_juego.assign([-3, 0, 3])
	respawn_obstaculos_medio_scene(obstaculos_elegibles, inicio_suelo_3, fin_suelo_3)
	var espacios_libres_1 = posiciones_libres_suelo(-510, -680, 1)
	spawn_monedas(espacios_libres_1, 40)
	# Falta añadir monedas en las otras partes del nivel y en las zonas donde se elige donde hacer tp.

## Emite la señal de derrota si el jugador cae fuera de la plataforma de la sección.
func _on_area_caída_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.nivel_fallido.emit()
		print("Fin del juego")

# Instancia 15 obstáculos móviles en los carriles laterales (-3 y 3) dentro del rango
## delimitado por los marcadores y les asigna un Tween en bucle para que oscilen lateralmente.
func respawn_obstaculos_medio_scene(obstaculos: Array[PackedScene], posicion_incial_suelo: Marker3D, posicion_final_suelo: Marker3D) -> void:
	var carriles_seccion: Array[int] = [-3, 3]
	for i in range(0, 15):
		var obstaculo_elegido = obstaculos.pick_random()
		var new_obstaculo = obstaculo_elegido.instantiate()
		new_obstaculo.position = Vector3(carriles_seccion.pick_random(), 0.5, randi_range(posicion_incial_suelo.position.z, posicion_final_suelo.position.z))
		add_child(new_obstaculo)
		var tween = new_obstaculo.create_tween().set_loops()
		if new_obstaculo.position.x == -3:
			tween.tween_property(new_obstaculo, "position:x", 3, 1.5)
			tween.tween_property(new_obstaculo, "position:x", -3, 1.5)
		elif new_obstaculo.position.x == 3:
			tween.tween_property(new_obstaculo, "position:x", -3, 1.5)
			tween.tween_property(new_obstaculo, "position:x", 3, 1.5)

## Instancia `cantidad` monedas en ubicaciones seleccionadas al azar dentro de `posiciones`.
func spawn_monedas(posiciones: Array[Vector3i], cantidad: int) -> void:
	for i in range(0,cantidad):
		var moneda = monedas.instantiate()
		moneda.position = posiciones.pick_random()
		add_child(moneda)

## Escanea el GridMap entre las coordenadas Z `fin` e `inicio` a la altura `nivel_suelo`
## y retorna todas las celdas vacías disponibles en los carriles de juego.
func posiciones_libres_suelo(inicio: int, fin: int, nivel_suelo: int) -> Array[Vector3i]:
	var posiciones_libres: Array[Vector3i] = []
	for carril in Game.carriles_juego:
		for z in range(fin, inicio):
			var celda = Vector3i(carril, nivel_suelo, z)
			if grid_map.get_cell_item(celda) == -1:
				posiciones_libres.append(celda)
	return posiciones_libres

## Emite la señal global de nivel completado cuando el jugador cruza el área de meta final.
func _on_area_meta_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.nivel_completado.emit()

## Notifica al sistema global que el jugador alcanzó el primer checkpoint de esta sección.
func _on_check_point_1_nivel_dos_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

## Notifica al sistema global que el jugador alcanzó el segundo checkpoint de esta sección.
func _on_check_point_2_nivel_dos_2_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

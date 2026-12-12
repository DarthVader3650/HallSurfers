extends Node3D

# Largo camino de paredes: 280 m

@export var obstaculo_pared: PackedScene
@export var monedas: PackedScene

@onready var inicio_seccion_paredes: Marker3D = %InicioSeccionParedes
@onready var fin_seccion_paredes: Marker3D = %FinSeccionParedes
@onready var grid_map: GridMap = $GridMap

## Genera los 5 pares de paredes móviles alternadas y distribuye monedas en los dos
## tramos transitables de la sección.
func _ready() -> void:
	respawn_obstaculo_pared(obstaculo_pared, inicio_seccion_paredes, fin_seccion_paredes)
	var espacios_libres_1 = posiciones_libres_suelo(0, -130, 1)
	var espacios_libres_2 = posiciones_libres_suelo(-265, -545, 1)
	spawn_monedas(espacios_libres_1, 25)
	spawn_monedas(espacios_libres_2, 40)

## Instancia 5 pares de paredes en los carriles derecho (x=3) e izquierdo (x=-3) a lo largo
## del pasillo, desfasando aleatoriamente cuál de las dos inicia con pausa para alternar el paso.
func respawn_obstaculo_pared(obstaculo: PackedScene, posicion_incial_suelo: Marker3D, posicion_final_suelo: Marker3D) -> void:
	for i in range(0, 5):
		var new_obstaculo = obstaculo.instantiate()
		var new_obstaculo_2 = obstaculo.instantiate()
		var random_number = [1, 2].pick_random()
		var posicion_z = randi_range(posicion_incial_suelo.position.z, posicion_incial_suelo.position.z - 50)
		new_obstaculo.position = Vector3(3, 0.5, posicion_z)
		new_obstaculo_2.position = Vector3(-3, 0.5, posicion_z)
		add_child(new_obstaculo)
		add_child(new_obstaculo_2)
		if random_number == 1:
			animacion_obstaculo_pared(new_obstaculo, true)
			animacion_obstaculo_pared(new_obstaculo_2, false)
		elif random_number == 2:
			animacion_obstaculo_pared(new_obstaculo, false)
			animacion_obstaculo_pared(new_obstaculo_2, true)
		posicion_incial_suelo.position.z -= 50

## Crea un Tween cíclico que eleva y desciende verticalmente una pared obstáculo,
## aplicando un desfase inicial de 2.5 s si `con_intervalo` es verdadero.
func animacion_obstaculo_pared(obstaculo: Node3D, con_intervalo: bool) -> void:
	var tween = obstaculo.create_tween().set_loops()
	if con_intervalo:
		tween.tween_interval(2.5)
	tween.tween_property(obstaculo, "position:y", 3.5, 1.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(obstaculo, "position:y", 0.5, 2.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)

## Instancia `cantidad` monedas en posiciones seleccionadas al azar dentro de `posiciones`.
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

## Emite la señal de derrota si el jugador cae fuera de la pista hacia la zona inferior.
func _on_area_caida_nivel_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.nivel_fallido.emit()
		#print("Fin del juego")

## Notifica al sistema global que el jugador alcanzó el primer checkpoint de esta sección.
func _on_check_point_1_nivel_dos_seccion_1_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

## Notifica al sistema global que el jugador alcanzó el segundo checkpoint de esta sección.
func _on_check_point_2_nivel_dos_seccion_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.llego_a_checkpoint.emit()

extends Node3D

@export var obstaculos_suelo_3: PackedScene
@export var segundos_obstaculos_suelo_3: PackedScene
@onready var inicio_suelo_3: Marker3D = %InicioSuelo3
@onready var fin_suelo_3: Marker3D = %FinSuelo3

var obstaculos_elegibles: Array[PackedScene]

# Emitir una señal de "se tocó el tepe" y que en ese momento se cargue el suelo
# y sus obstáculos movedizos.

#for i in range(0,10):
		#var moneda = monedas.instantiate()
		#moneda.position = Vector3i(Game.carriles_juego.pick_random(), 1, posicion_z_libre.pick_random())
		#add_child(moneda)

func _ready() -> void:
	obstaculos_elegibles = [obstaculos_suelo_3, segundos_obstaculos_suelo_3]
	Game.carriles_juego.assign([-3, 0, 3])
	respawn_obstaculos_medio_scene(obstaculos_elegibles, inicio_suelo_3, fin_suelo_3)

func _on_area_caída_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		print("Fin del juego")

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

func _on_area_meta_body_entered(body: Node3D) -> void:
	pass # Replace with function body.

extends Node3D

@export var obstaculos_suelo_3: PackedScene
@onready var inicio_suelo_3: Marker3D = %InicioSuelo3
@onready var fin_suelo_3: Marker3D = %FinSuelo3

var carriles: Array = [-3, 0, 3]

# Emitir una señal de "se tocó el tepe" y que en ese momento se cargue el suelo
# y sus obstáculos movedizos.

#for i in range(0,10):
		#var moneda = monedas.instantiate()
		#moneda.position = Vector3i(carriles.pick_random(), 1, posicion_z_libre.pick_random())
		#add_child(moneda)

func _ready() -> void:
	respawn_obstaculos_scene(obstaculos_suelo_3, inicio_suelo_3, fin_suelo_3)

func _on_area_caída_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		print("Fin del juego")

func respawn_obstaculos_scene(obstaculo: PackedScene, posicion_incial_suelo: Marker3D, posicion_final_suelo: Marker3D) -> void:
	for i in range(0, 5):
		var new_obstaculo = obstaculo.instantiate()
		new_obstaculo.position = Vector3(carriles.pick_random(), 0.5, randi_range(posicion_incial_suelo.position.z, posicion_final_suelo.position.z))
		add_child(new_obstaculo)
		var tween = new_obstaculo.create_tween().set_loops()
		tween.tween_property(new_obstaculo, "position:y", 1.5, 1.0)
		tween.tween_property(new_obstaculo, "position:y", 0.5, 1.0)
		

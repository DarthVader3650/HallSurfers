extends Node3D

@export var obstaculo_pared: PackedScene

@onready var inicio_seccion_paredes: Marker3D = %InicioSeccionParedes
@onready var fin_seccion_paredes: Marker3D = %FinSeccionParedes

func _ready() -> void:
	respawn_obstaculo_pared(obstaculo_pared, inicio_seccion_paredes, fin_seccion_paredes)

func respawn_obstaculo_pared(obstaculo: PackedScene, posicion_incial_suelo: Marker3D, posicion_final_suelo: Marker3D) -> void:
	for i in range(0, 5):
		var new_obstaculo = obstaculo.instantiate()
		var new_obstaculo_2 = obstaculo.instantiate()
		var random_number = [1, 2].pick_random()
		var posicion_z = randi_range(posicion_incial_suelo.position.z, posicion_final_suelo.position.z)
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
		posicion_incial_suelo.position.z -= 15

func animacion_obstaculo_pared(obstaculo: Node3D, con_intervalo: bool) -> void:
	var tween = obstaculo.create_tween().set_loops()
	if con_intervalo:
		tween.tween_interval(2.5)
	tween.tween_property(obstaculo, "position:y", 3.5, 1.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(obstaculo, "position:y", 0.5, 2.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)

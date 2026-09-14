extends StaticBody3D

@onready var boton_mesh: MeshInstance3D = %BotonMesh

func teletransportar(body: Node3D, destination: Vector3) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(body, "position", destination, 3.0)
	tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await tween.finished

func _on_area_teleport_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		if body.position.x == 0:
			teletransportar(body, Vector3(0, body.position.y, body.position.z - 180))
		if body.position.x == 3:
			teletransportar(body, Vector3(150, body.position.y, body.position.z - 180))
			Game.carriles_juego.assign([147, 150, 153])
		if body.position.x == -3:
			teletransportar(body, Vector3(-150, body.position.y, body.position.z - 180))
			Game.carriles_juego.assign([-147, -150, -153])

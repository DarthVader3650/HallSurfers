extends Area3D

func _physics_process(delta):
	rotation.y += delta

func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.monedas_recolectadas += 1
		queue_free()

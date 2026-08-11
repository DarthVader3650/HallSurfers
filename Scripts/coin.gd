extends Area3D

var speed_rotation = 10

func _physics_process(delta):
	rotation.y += delta

func _on_body_entered(body):
	if body.is_in_group("Player"):
		queue_free()

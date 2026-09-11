extends StaticBody3D

@onready var area_impulso: Area3D = %AreaImpulso

func _on_area_impulso_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.velocity.y = 6.5

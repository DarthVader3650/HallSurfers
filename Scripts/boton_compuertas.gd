extends StaticBody3D

@onready var primera_pared: StaticBody3D = $"../PrimeraPared"
@onready var segunda_pared: StaticBody3D = $"../SegundaPared"

func abrir_compuertas(pared_1: StaticBody3D, pared_2: StaticBody3D) -> void:
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(pared_1, "position:x", pared_1.position.x - 6, 1.5)
	tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(pared_2, "position:x", pared_2.position.x + 6, 1.5)
	tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.set_parallel(false)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		abrir_compuertas(primera_pared, segunda_pared)

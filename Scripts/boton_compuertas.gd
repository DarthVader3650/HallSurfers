extends StaticBody3D

@onready var primera_pared: StaticBody3D = $"../PrimeraPared"
@onready var segunda_pared: StaticBody3D = $"../SegundaPared"

var opciones_compuertas: Array[int] = [1, 2, 3]

func abrir_compuertas(pared_1: StaticBody3D, pared_2: StaticBody3D) -> void:
	var opcion_utilizada: int = opciones_compuertas.pick_random()
	if opcion_utilizada == 1:
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(pared_1, "position:x", pared_1.position.x - 6, 1.5)
		tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tween.tween_property(pared_2, "position:x", pared_2.position.x + 6, 1.5)
		tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tween.set_parallel(false)
	elif opcion_utilizada == 2:
		var tween = create_tween()
		tween.tween_property(pared_1, "position:y", 6.0, 1.5)
		tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	elif opcion_utilizada == 3:
		var tween = create_tween()
		tween.tween_property(pared_2, "position:y", 6.0, 1.5)
		tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		abrir_compuertas(primera_pared, segunda_pared)

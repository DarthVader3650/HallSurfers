extends StaticBody3D

@onready var primera_pared: StaticBody3D = $"../PrimeraPared"
@onready var segunda_pared: StaticBody3D = $"../SegundaPared"

## Identificadores de los patrones de apertura disponibles (1: lateral ambas, 2: elevar pared 1, 3: elevar pared 2).
var opciones_compuertas: Array[int] = [1, 2, 3]

## Selecciona al azar un patrón de apertura y anima mediante Tweens el desplazamiento
## de una o ambas paredes que bloquean el paso.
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

## Detecta cuando el jugador (CharacterBody3D) entra en el área de activación y abre las compuertas.
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		abrir_compuertas(primera_pared, segunda_pared)

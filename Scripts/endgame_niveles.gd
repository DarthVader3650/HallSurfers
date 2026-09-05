extends CanvasLayer

@onready var reiniciar: Button = %Reiniciar
@onready var volver: Button = %Volver
@onready var titulo_endgame: Label = %TituloEndgame

func _on_reiniciar_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/nivel_uno.tscn")

func _on_volver_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

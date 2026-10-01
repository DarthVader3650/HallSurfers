extends Control

@onready var siguiente_button: Button = %SiguienteButton
@onready var volver_button: Button = %VolverButton

func _ready() -> void:
	pass

func _on_siguiente_button_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

func _on_volver_button_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

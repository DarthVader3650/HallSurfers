extends Control

@onready var start: Button = $Panel/VBoxContainer/Start
@onready var marcadores: Button = $Panel/VBoxContainer/Marcadores
@onready var desafíos: Button = $Panel/VBoxContainer/Desafíos

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

func _on_marcadores_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/marcadores.tscn")

func _on_desafíos_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/desafíos.tscn")

func _on_tienda_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/tienda.tscn")
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

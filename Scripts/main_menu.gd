extends Control

@onready var start: Button = $Panel/VBoxContainer/Start
@onready var options: Button = $Panel/VBoxContainer/Options
@onready var quit: Button = $Panel/VBoxContainer/Quit

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/selector_usuarios.tscn")

func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/configuracion.tscn")

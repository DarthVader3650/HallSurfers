extends Control

@onready var start: Button = $Panel/VBoxContainer/Start



func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

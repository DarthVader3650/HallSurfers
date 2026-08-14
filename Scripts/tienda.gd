extends Control

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/menu.tscn")

func _ready() -> void:
	grab_focus()

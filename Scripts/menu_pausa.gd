extends CanvasLayer

@onready var resume: Button = $VBoxContainer/resume
@onready var restart: Button = $VBoxContainer/restart
@onready var menu: Button = $VBoxContainer/menu
@onready var quit: Button = $VBoxContainer/quit
@onready var canvas_layer_2: CanvasLayer = $"../CanvasLayer2"

func _ready() -> void:
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause() -> void:
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	if pausar:
		resume.grab_focus()

func _on_resume_pressed() -> void:
	hide()
	get_tree().paused = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/world.tscn")
	
func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

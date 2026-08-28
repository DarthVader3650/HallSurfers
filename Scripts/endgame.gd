extends CanvasLayer

@onready var reiniciar: Button = $VBoxContainer/Reiniciar
@onready var volver: Button = $VBoxContainer/Volver
@onready var timer: Timer = $"../Timer"

func _ready() -> void:
	hide()
	timer.timeout.connect(toggle_pause)

func toggle_pause() -> void:
	timer.stop()
	await get_tree().create_timer(0.1).timeout
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	if pausar:
		reiniciar.grab_focus()

func _on_reiniciar_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

func _on_volver_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

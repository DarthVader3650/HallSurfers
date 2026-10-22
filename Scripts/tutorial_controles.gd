extends Control

@onready var siguiente_button: Button = %SiguienteButton
@onready var volver_button: Button = %VolverButton

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

func _ready() -> void:
	pass

func _on_siguiente_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

func _on_volver_button_pressed() -> void:
	UiSound.reproducir(back_sound)
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

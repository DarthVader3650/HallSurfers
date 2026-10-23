extends Control

@export var imagenes_tutorial: Array[TextureRect]
@onready var atras_button: Button = %AtrasButton
@onready var siguiente_button: Button = %SiguienteButton

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

func _ready() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

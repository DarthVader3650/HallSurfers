extends Control

@export var imagenes_tutorial: Array[Texture2D]
@export var textos_tutorial: Array[String]
@onready var atras_button: Button = %AtrasButton
@onready var siguiente_button: Button = %SiguienteButton
@onready var imagen_actual: TextureRect = %ImagenActual
@onready var mensaje: Label = %Mensaje
var numero_imagen: int = 0

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Detiene la música de menú, asigna el foco al botón siguiente y carga la primera diapositiva.
func _ready() -> void:
	MenuMusic.stop()
	siguiente_button.grab_focus()
	imagen_actual.texture = imagenes_tutorial[0]
	mensaje.text = textos_tutorial[0]

## Regresa a la pantalla de título inicial al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

## Retrocede a la diapositiva anterior del tutorial sin desbordar por debajo del índice 0.
func _on_atras_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	numero_imagen -= 1
	if numero_imagen <= 0:
		numero_imagen = 0
		imagen_actual.texture = imagenes_tutorial[0]
		mensaje.text = textos_tutorial[0]
		return
	imagen_actual.texture = imagenes_tutorial[numero_imagen]
	mensaje.text = textos_tutorial[numero_imagen]

## Avanza a la siguiente diapositiva del tutorial deteniéndose en el último elemento disponible.
func _on_siguiente_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	numero_imagen += 1
	if numero_imagen >= imagenes_tutorial.size():
		numero_imagen = imagenes_tutorial.size()-1
		imagen_actual.texture = imagenes_tutorial[imagenes_tutorial.size()-1]
		mensaje.text = textos_tutorial[imagenes_tutorial.size()-1]
		return
	imagen_actual.texture = imagenes_tutorial[numero_imagen]
	mensaje.text = textos_tutorial[numero_imagen]

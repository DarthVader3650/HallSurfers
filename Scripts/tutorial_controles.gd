extends Control

@onready var siguiente_button: Button = %SiguienteButton
@onready var volver_button: Button = %VolverButton
@onready var no_mostrar_button: Button = %NoMostrarButton

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

func _ready() -> void:
	pass

## Continúa hacia la pantalla de selección de modo de jugabilidad.
func _on_siguiente_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

## Regresa al menú principal de usuario al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Regresa al menú principal de usuario al presionar el botón de volver.
func _on_volver_button_pressed() -> void:
	UiSound.reproducir(back_sound)
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Desactiva la aparición automática de esta guía durante el resto de la sesión,
## confirma visualmente la acción y desvanece el botón transfiriendo el foco a "Siguiente".
func _on_no_mostrar_button_pressed() -> void:
	Game.mostrar_tutorial_controles = false
	var tween = create_tween()
	tween.tween_property(no_mostrar_button, "text", "¡Perfecto!", 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	var tween_2 = create_tween()
	tween_2.tween_property(no_mostrar_button, "modulate:a", 0.0, 2.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween_2.finished
	no_mostrar_button.visible = false
	siguiente_button.grab_focus()

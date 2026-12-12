extends Control

@onready var correr_sin_parar: Button = %CorrerSinParar
@onready var niveles: Button = %Niveles
@onready var niveles_container: VBoxContainer = %NivelesContainer
@onready var nivel_1: Button = %Nivel1
@onready var nivel_2: Button = %Nivel2
@onready var grado: Label = %Grado
@onready var rotacion: Label = %Rotacion

var niveles_presionado: bool = false
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Reproduce la música de selección, muestra en pantalla los parámetros clínicos activos
## (flexión y velocidad de rotación) y reinicia el nivel escogido y contador de reintentos.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2024-11-20.ogg"))
	grado.text += str(Game.grado_de_flexion) + "°"
	rotacion.text += str(Game.velocidad_rotacion) + " (rad/s)"
	Game.nivel_escogido = 0
	Game.reintentos_jugador = 1

## Gestiona la acción "volver": si el submenú de niveles está abierto, revierte la animación
## hacia la vista principal de modos; de lo contrario, regresa al menú principal.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver") and niveles_presionado:
		if niveles_presionado:
			UiSound.reproducir(back_sound)
			correr_sin_parar.show()
			var tween = get_tree().create_tween()
			tween.set_parallel(true)
			tween.tween_property(correr_sin_parar, "modulate:a", 1.0, 0.5)
			tween.tween_property(niveles, "position", Vector2(niveles.position.x + 370, 0.0), 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
			correr_sin_parar.mouse_filter = Control.MOUSE_FILTER_STOP
			correr_sin_parar.focus_mode = Control.FOCUS_ALL
			niveles.mouse_filter = Control.MOUSE_FILTER_STOP
			niveles.focus_mode = Control.FOCUS_ALL
			niveles.grab_focus()
			niveles_presionado = false
			niveles_container.visible = false
			nivel_1.release_focus()
			nivel_2.release_focus()
	elif event.is_action_pressed("volver") and not niveles_presionado:
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Selecciona el modo infinito (`nivel_escogido = 0`) y avanza a la pantalla de calibración.
func _on_correr_sin_parar_pressed() -> void:
	Game.nivel_escogido = 0
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/calibracion_ui.tscn")

## Desvanece el botón de modo infinito, desplaza el botón "Niveles" hacia la izquierda
## y despliega las opciones de Nivel 1 y Nivel 2.
func _on_niveles_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	if not niveles_presionado:
		correr_sin_parar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		correr_sin_parar.focus_mode = Control.FOCUS_NONE
		niveles.mouse_filter = Control.MOUSE_FILTER_IGNORE
		niveles.focus_mode = Control.FOCUS_NONE
		#correr_sin_parar.release_focus()
		var tween = get_tree().create_tween()
		tween.set_parallel(true)
		tween.tween_property(niveles, "position", correr_sin_parar.position, 2.5)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_QUINT)
		tween.tween_property(correr_sin_parar, "modulate:a", 0.0, 2.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
		tween.set_parallel(false)
		await tween.finished
		nivel_1.grab_focus()
		nivel_2.grab_focus()
		niveles_container.visible = true
		niveles_presionado = true
	else:
		pass

## Selecciona el Nivel 1 y avanza a la pantalla de calibración de Joy-Con.
func _on_nivel_1_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.nivel_escogido = 1
	get_tree().change_scene_to_file("res://UI/calibracion_ui.tscn")

## Selecciona el Nivel 2 y avanza a la pantalla de calibración de Joy-Con.
func _on_nivel_2_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.nivel_escogido = 2
	get_tree().change_scene_to_file("res://UI/calibracion_ui.tscn")

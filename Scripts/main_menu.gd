extends Control

@onready var start: Button = $Panel/VBoxContainer/Start
@onready var options: Button = $Panel/VBoxContainer/Options
@onready var quit: Button = $Panel/VBoxContainer/Quit
@onready var warning_label: Label = %WarningLabel
@onready var bienvenida: Label = %Bienvenida
@onready var intro_controles: Panel = %IntroControles
@onready var main_container: MarginContainer = %MainContainer
@onready var password_text: LineEdit = %PasswordText
var pop_up_en_pantalla: bool
var ruta_archivo: String = "user://contra.txt"
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Reproduce la música de introducción, muestra la pantalla inicial de controles si es
## la primera apertura de la sesión y despliega el saludo correspondiente al usuario activo.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2025-12-11_INTRO.ogg"))
	if not Game.intro_juego_vista:
		var tween = create_tween()
		tween.tween_property(main_container, "modulate:a", 1.0, 3.0)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		await get_tree().create_timer(2.0).timeout
		var tween_2 = create_tween()
		tween_2.tween_property(intro_controles, "modulate:a", 0.0, 1.0)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		intro_controles.visible = false
		main_container.visible = false
		Game.intro_juego_vista = true
	else:
		intro_controles.visible = false
		main_container.visible = false
	pop_up_en_pantalla = false
	var user = Game.get_current_user()
	if user.id == 0:
		pass
	elif user.id != 0 and not Game.mensaje_bienvenida_mostrado:
		Game.mensaje_bienvenida_mostrado = true
		Game.mostrar_tutorial_controles = true
		warning_label.text = "¡Perfil seleccionado! Hola " + user.name
		popUp_message()
	elif Game.mensaje_bienvenida_mostrado:
		bienvenida.text = " ¡Hola " + user.name + "!"

## Cierra la aplicación.
func _on_quit_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().quit()

## Verifica si existe un perfil seleccionado antes de avanzar al menú principal del juego;
## si no hay perfil activo, muestra una advertencia flotante.
func _on_start_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var user = Game.get_current_user()
	if user.id == 0:
		popUp_message()
	else:
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Si no existe contraseña registrada, redirige a crear una; de lo contrario,
## despliega el campo de texto para autenticar el ingreso a opciones clínicas.
func _on_options_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	if not FileAccess.file_exists(ruta_archivo):
		get_tree().change_scene_to_file("res://UI/word_creation.tscn")
	else:
		options.modulate.a = 0.0
		password_text.visible = true
		password_text.grab_focus()

## Anima la aparición ascendente y posterior desvanecimiento de `warning_label`.
func popUp_message() -> void:
	var posicion_inicial = warning_label.position
	var posicion_visible = Vector2(posicion_inicial.x, posicion_inicial.y - 60)  # sube 200px
	if not pop_up_en_pantalla:
		pop_up_en_pantalla = true
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(warning_label, "modulate:a", 1.0, 1.5)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		tween.tween_property(warning_label, "position", posicion_visible, 2.0)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		
		var tween_2 = create_tween()
		tween_2.set_parallel(true)
		tween_2.tween_property(warning_label, "modulate:a", 0.0, 1.5)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		tween_2.tween_property(warning_label, "position", posicion_inicial, 2.0)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		pop_up_en_pantalla = false

## Abre la escena de créditos del proyecto.
func _on_credits_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/creditos.tscn")

## Valida la contraseña ingresada contra el archivo local; si coincide, accede a
## `configuracion.tscn`, y si falla, muestra un aviso temporal en el campo de texto.
func _on_password_text_submitted(new_text: String) -> void:
	var archivo = FileAccess.open(ruta_archivo, FileAccess.READ)
	var data_archivo = archivo.get_as_text()
	archivo.close()
	if new_text == data_archivo:
		UiSound.reproducir(aceptar_sound)
		get_tree().change_scene_to_file("res://UI/configuracion.tscn")
	else:
		UiSound.reproducir(back_sound)
		password_text.secret = false
		password_text.text = "Contraseña incorrecta"
		await get_tree().create_timer(1.0).timeout
		password_text.secret = true
		password_text.text = ""

## Abre la escena del tutorial interactivo.
func _on_tutorial_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/tutorial.tscn")

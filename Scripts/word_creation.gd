extends Control

@onready var password_1: LineEdit = %Password_1
@onready var password_2: LineEdit = %Password_2
@onready var mensaje: Label = %Mensaje
var contrasena_1_escrita: bool = false
var confirmacion_escrita: bool = false
var contrasena_1: String
var confirmacion: String
var ruta_archivo: String = "user://contra.txt"

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const alert_sound = preload("res://Audio/SoundEffects/UI/Retro6.ogg")

## Detiene la música de menú y asigna el foco al primer campo de contraseña.
func _ready() -> void:
	MenuMusic.stop()
	password_1.grab_focus()

## Guarda el texto ingresado en el primer campo al confirmar con Enter y traslada el foco al segundo.
func _on_password_1_text_submitted(new_text: String) -> void:
	contrasena_1 = new_text
	password_2.grab_focus()

## Valida coincidencia y longitud mínima al enviar el segundo campo con Enter;
## si es válida, guarda la contraseña en disco y redirige a configuración.
func _on_password_2_text_submitted(new_text: String) -> void:
	confirmacion = new_text
	if contrasena_1 != confirmacion:
		UiSound.reproducir(alert_sound)
		mensaje.text = "Las contraseñas no coinciden"
		var tween = create_tween()
		tween.tween_property(mensaje, "modulate:a", 1.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		var tween_2 = create_tween()
		tween_2.tween_property(mensaje, "modulate:a", 0.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		return
	elif contrasena_1.is_empty() and confirmacion.is_empty():
		UiSound.reproducir(alert_sound)
		mensaje.text = "La contraseña debe tener al menos un carácter"
		var tween = create_tween()
		tween.tween_property(mensaje, "modulate:a", 1.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		var tween_2 = create_tween()
		tween_2.tween_property(mensaje, "modulate:a", 0.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		return
	else:
		UiSound.reproducir(aceptar_sound)
		if not FileAccess.file_exists(ruta_archivo):
			var file = FileAccess.open(ruta_archivo, FileAccess.WRITE)
			file.close()
		var archivo = FileAccess.open(ruta_archivo, FileAccess.WRITE)
		archivo.store_string(confirmacion)
		archivo.close()
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://UI/configuracion.tscn")

## Ejecuta la misma validación y persistencia de contraseña al presionar el botón "Confirmar".
func _on_confirmar_pressed() -> void:
	if contrasena_1 != confirmacion:
		UiSound.reproducir(alert_sound)
		mensaje.text = "Las contraseñas no coinciden"
		var tween = create_tween()
		tween.tween_property(mensaje, "modulate:a", 1.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		var tween_2 = create_tween()
		tween_2.tween_property(mensaje, "modulate:a", 0.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		return
	elif contrasena_1.is_empty() and confirmacion.is_empty():
		UiSound.reproducir(alert_sound)
		mensaje.text = "La contraseña debe tener al menos un carácter"
		var tween = create_tween()
		tween.tween_property(mensaje, "modulate:a", 1.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		var tween_2 = create_tween()
		tween_2.tween_property(mensaje, "modulate:a", 0.0, 1.5)\
					.set_ease(Tween.EASE_OUT)\
					.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		return
	else:
		UiSound.reproducir(aceptar_sound)
		if not FileAccess.file_exists(ruta_archivo):
			var file = FileAccess.open(ruta_archivo, FileAccess.WRITE)
			file.close()
		var archivo = FileAccess.open(ruta_archivo, FileAccess.WRITE)
		archivo.store_string(confirmacion)
		archivo.close()
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://UI/configuracion.tscn")

## Cancela la creación de contraseña y regresa al menú inicial.
func _on_cancelar_pressed() -> void:
	UiSound.reproducir(back_sound)
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

## Sincroniza en tiempo real el texto escrito en el primer campo de contraseña.
func _on_password_1_text_changed(new_text: String) -> void:
	contrasena_1 = new_text

## Sincroniza en tiempo real el texto escrito en el campo de confirmación.
func _on_password_2_text_changed(new_text: String) -> void:
	confirmacion = new_text

## Regresa a la pantalla principal al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

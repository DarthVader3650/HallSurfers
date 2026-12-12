extends Control

@export var tarjetas_icono: PackedScene
@onready var iconos_user_container: GridContainer = %IconosUserContainer
@onready var fondo_confirmacion: ColorRect = %FondoConfirmacion
@onready var confirmacion_container: VBoxContainer = %ConfirmacionContainer
@onready var icono_cambiado: Label = %IconoCambiado
@onready var nuevo_nombre: LineEdit = %NuevoNombre
@onready var cambiar_button: Button = %CambiarButton
@onready var si_button: Button = %SiButton
@onready var no_button: Button = %NoButton
@export var iconos: Array[SkinData]
@onready var label_cambiar_icono: Label = %LabelCambiarIcono

var iconos_id: Array
var grupo_iconos_jugador = ButtonGroup.new()
var nombre_archivo_icono: String
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

var user: Game.UserData = Game.get_current_user()

## Mapea los IDs del catálogo, pobla la grilla con los íconos desbloqueados por el usuario
## y muestra un mensaje informativo si el inventario está vacío.
func _ready() -> void:
	iconos_id = iconos.map(get_id_iconos)
	nuevo_nombre.grab_focus()
	get_iconos_user()
	if iconos_user_container.get_children().size() == 0:
		label_cambiar_icono.text += "No hay íconos en el inventario"

## Gestiona la entrada para regresar a la vista de perfil al presionar "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/vista_perfil.tscn")

## Instancia en la grilla únicamente las tarjetas correspondientes a los IDs de skins
## que el usuario posee en su lista `user.skins_id`.
func get_iconos_user() -> void:
	for i in range(iconos_id.size()):
		if iconos_id[i] in user.skins_id:
			var nueva_tarjeta = tarjetas_icono.instantiate()
			iconos_user_container.add_child(nueva_tarjeta)
			nueva_tarjeta.setear_imagen(iconos[i].icono)
			nueva_tarjeta.button_group = grupo_iconos_jugador
			nueva_tarjeta.icono_seleccionado.connect(_on_icono_user_seleccionado)

## Función auxiliar para extraer el identificador numérico de un recurso SkinData.
func get_id_iconos(icono: SkinData) -> int:
	return icono.id

## Bloquea el foco de los controles de fondo y despliega el diálogo modal de confirmación
## cuando el usuario hace clic sobre una tarjeta de ícono.
func _on_icono_user_seleccionado(nombre_archivo: String) -> void:
	UiSound.reproducir(aceptar_sound)
	var lista_botones := grupo_iconos_jugador.get_buttons()
	for b in lista_botones:
		b.focus_mode = Control.FOCUS_NONE
	nuevo_nombre.focus_mode = Control.FOCUS_NONE
	cambiar_button.focus_mode = Control.FOCUS_NONE
	nombre_archivo_icono = nombre_archivo
	fondo_confirmacion.visible = true
	var tween = create_tween()
	tween.tween_property(confirmacion_container, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	si_button.grab_focus()

## Confirma el cambio de ícono, guarda el perfil si hubo modificación, cierra el modal,
## restaura el foco de la interfaz y anima un mensaje flotante de retroalimentación.
func _on_si_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var posicion_normal_mensaje = icono_cambiado.position
	var posicion_nueva = Vector2(posicion_normal_mensaje.x, posicion_normal_mensaje.y - 100)
	if user.icono == nombre_archivo_icono:
		icono_cambiado.text = "Ya tienes seleccionado ese ícono"
	else:
		user.icono = nombre_archivo_icono
		Game.save_game()
		icono_cambiado.text = "¡Ícono cambiado!"
	
	var tween = create_tween()
	tween.tween_property(confirmacion_container, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	
	fondo_confirmacion.visible = false
	
	nuevo_nombre.focus_mode = Control.FOCUS_ALL
	cambiar_button.focus_mode = Control.FOCUS_ALL
	var lista_botones := grupo_iconos_jugador.get_buttons()
	for b in lista_botones:
		b.focus_mode = Control.FOCUS_ALL
	lista_botones[0].grab_focus()
	
	var tween_2 = create_tween()
	tween_2.set_parallel(true)
	tween_2.tween_property(icono_cambiado, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween_2.tween_property(icono_cambiado, "position", posicion_nueva, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween_2.finished
	
	var tween_3 = create_tween()
	tween_3.set_parallel(true)
	tween_3.tween_property(icono_cambiado, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween_3.tween_property(icono_cambiado, "position", posicion_normal_mensaje, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween_3.finished

## Cancela la selección de ícono, oculta el diálogo de confirmación y devuelve el foco a la grilla.
func _on_no_button_pressed() -> void:
	UiSound.reproducir(back_sound)
	var tween = create_tween()
	tween.tween_property(confirmacion_container, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	fondo_confirmacion.visible = false
	nuevo_nombre.focus_mode = Control.FOCUS_ALL
	cambiar_button.focus_mode = Control.FOCUS_ALL
	var lista_botones := grupo_iconos_jugador.get_buttons()
	for b in lista_botones:
		b.focus_mode = Control.FOCUS_ALL
	lista_botones[0].grab_focus()

## Valida que el campo de texto no esté vacío, actualiza y guarda el nombre del usuario
## y despliega una animación flotante confirmando el cambio.
func _on_cambiar_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var posicion_normal_mensaje = icono_cambiado.position
	var posicion_nueva = Vector2(posicion_normal_mensaje.x, posicion_normal_mensaje.y - 100)
	if nuevo_nombre.text != "":
		user.name = nuevo_nombre.text
		Game.save_game()
		icono_cambiado.text = "¡Nombre cambiado!"
	else:
		return
		
	var tween_2 = create_tween()
	tween_2.set_parallel(true)
	tween_2.tween_property(icono_cambiado, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween_2.tween_property(icono_cambiado, "position", posicion_nueva, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween_2.finished
	
	var tween_3 = create_tween()
	tween_3.set_parallel(true)
	tween_3.tween_property(icono_cambiado, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween_3.tween_property(icono_cambiado, "position", posicion_normal_mensaje, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween_3.finished
	
	

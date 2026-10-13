extends Control

@export var tarjetas_icono: PackedScene
@onready var iconos_user_container: GridContainer = %IconosUserContainer
@onready var fondo_confirmacion: ColorRect = %FondoConfirmacion
@onready var confirmacion_container: VBoxContainer = %ConfirmacionContainer
@onready var icono_cambiado: Label = %IconoCambiado
@export var iconos: Array[SkinData]

var iconos_id: Array
var grupo_iconos_jugador = ButtonGroup.new()
var nombre_archivo_icono: String

var user: Game.UserData = Game.get_current_user()

func _ready() -> void:
	iconos_id = iconos.map(get_id_iconos)
	get_iconos_user()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/vista_perfil.tscn")

func get_iconos_user() -> void:
	for i in range(iconos_id.size()):
		if iconos_id[i] in user.skins_id:
			var nueva_tarjeta = tarjetas_icono.instantiate()
			iconos_user_container.add_child(nueva_tarjeta)
			nueva_tarjeta.setear_imagen(iconos[i].icono)
			nueva_tarjeta.button_group = grupo_iconos_jugador
			nueva_tarjeta.icono_seleccionado.connect(_on_icono_user_seleccionado)

func get_id_iconos(icono: SkinData) -> int:
	return icono.id

func _on_icono_user_seleccionado(nombre_archivo: String) -> void:
	nombre_archivo_icono = nombre_archivo
	fondo_confirmacion.visible = true
	var tween = create_tween()
	tween.tween_property(confirmacion_container, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished

func _on_si_button_pressed() -> void:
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
	

func _on_no_button_pressed() -> void:
	var tween = create_tween()
	tween.tween_property(confirmacion_container, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	fondo_confirmacion.visible = false

extends Control

var user: Game.UserData = Game.get_current_user()

@onready var foto_perfil: TextureRect = %FotoPerfil
@onready var nombre_usuario: Label = %NombreUsuario
@onready var monedas_usuario: Label = %MonedasUsuario
@onready var start: Button = $MarginContainer/GranContainer/BotonesContainer/Start
@onready var perfil: Button = %Perfil

const ICON = preload("uid://bh1byf0odu58h")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Carga la música de menú, actualiza el avatar, nombre, saldo de monedas y color favorito
## en la tarjeta de perfil superior, y asigna el foco inicial al botón de jugar.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2025-12-11_INTRO.ogg"))
	if user.icono == "":
		foto_perfil.texture = ICON
	else:
		var textura_icono: Texture2D = load(user.icono) as Texture2D
		foto_perfil.texture = textura_icono
	nombre_usuario.text = user.name
	monedas_usuario.text = "$" + str(user.monedas)
	var style_perfil_actual = perfil.get_theme_stylebox("normal")
	var nuevo_style: StyleBoxFlat = style_perfil_actual.duplicate()
	nuevo_style.bg_color = user.favorite_color
	perfil.add_theme_stylebox_override("normal", nuevo_style)
	start.grab_focus()

## Regresa a la pantalla de título inicial al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

## Inicia el flujo de juego: muestra el tutorial de controles si aún no se ha visto
## en esta sesión, o pasa directamente al selector de jugabilidad.
func _on_start_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	if Game.mostrar_tutorial_controles:
		get_tree().change_scene_to_file("res://UI/tutorial_controles.tscn")
	else:
		get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

## Abre la tabla de clasificación (leaderboard).
func _on_marcadores_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/marcadores.tscn")

## Abre la tienda de personalización (skins y banners).
func _on_tienda_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/tienda.tscn")

## Abre la ventana de logros y desafíos del jugador.
func _on_desafios_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/desafíos.tscn")

## Abre la vista detallada de estadísticas y edición del perfil activo.
func _on_perfil_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/vista_perfil.tscn")

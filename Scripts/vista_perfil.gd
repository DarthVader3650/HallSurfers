extends Control

var user: Game.UserData = Game.get_current_user()

@export var iconos: Array[SkinData]
@export var desafios: Array[DesafioData]

@onready var icono_usuario: TextureRect = %IconoUsuario
@onready var titulo_nombre_usuario: Label = %TituloNombreUsuario
@onready var cantidad_monedas: Label = %CantidadMonedas
@onready var cantidad_niveles: Label = %CantidadNiveles
@onready var niveles_bar: ProgressBar = %NivelesBar
@onready var cantidad_desafios: Label = %CantidadDesafios
@onready var desafios_bar: ProgressBar = %DesafiosBar
@onready var cantidad_skins: Label = %CantidadSkins
@onready var skins_bar: ProgressBar = %SkinsBar
@onready var cantidad_banners: Label = %CantidadBanners
@onready var banners_bar: ProgressBar = %BannersBar
@onready var puntuacion_mas_alta: Label = %PuntuacionMasAlta
@onready var intentos_totales: Label = %IntentosTotales
@onready var fecha_sesion: Label = %FechaSesion
@onready var config_button: Button = %ConfigButton
@onready var sesiones_totales: Button = %SesionesTotales
const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
const ICON = preload("uid://bh1byf0odu58h")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Carga la música de fondo, despliega el avatar, fecha actual, récords y barras de progreso
## (niveles, desafíos, skins y banners desbloqueados) del usuario activo.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2025-11-26.ogg"))
	var fecha_actual = Time.get_date_dict_from_system()
	if user.icono == "":
		icono_usuario.texture = ICON
	else:
		var textura_icono: Texture2D = load(user.icono) as Texture2D
		icono_usuario.texture = textura_icono
	fecha_sesion.text +=  str(fecha_actual["day"]) + "-" + str(fecha_actual["month"]) + "-" + str(fecha_actual["year"]) + " "
	titulo_nombre_usuario.text = user.name
	cantidad_monedas.text += str(user.monedas)
	cantidad_desafios.text = "%d/%d" % [user.desafios.filter(func (desafio: Game.Desafio) -> bool: return desafio.completado).size(), desafios.size()]
	desafios_bar.max_value = DESAFIO_DIAMANTE.max_valor
	desafios_bar.value = user.desafios.filter(func (desafio: Game.Desafio) -> bool: return desafio.completado).size()
	cantidad_skins.text = "%d/%d" % [user.skins_id.size(), iconos.size()]
	skins_bar.max_value = iconos.size()
	skins_bar.value = user.skins_id.size()
	cantidad_banners.text = "%d/1" % user.banners_id.size()
	banners_bar.max_value = 1
	banners_bar.value = user.banners_id.size()
	puntuacion_mas_alta.text += "%d" % user.mejor_puntuacion
	intentos_totales.text += str(user.partidas_totales)
	cantidad_niveles.text = "%d/%d" % [user.niveles_completados.size(), Game.cantidad_de_niveles]
	niveles_bar.max_value = Game.cantidad_de_niveles
	niveles_bar.value = user.niveles_completados.size()
	config_button.grab_focus()

## Regresa al menú principal de usuario al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Abre la pantalla de edición de nombre e ícono de perfil.
func _on_config_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/cambiar_icono.tscn")

## Abre el historial de sesiones realizadas y gráficos biométricos del usuario.
func _on_sesiones_totales_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/sesiones_realizadas.tscn")

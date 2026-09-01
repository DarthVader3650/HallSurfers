extends Control

var user: Game.UserData = Game.get_current_user()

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

func _ready() -> void:
	titulo_nombre_usuario.text = user.name
	cantidad_monedas.text += str(user.monedas)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

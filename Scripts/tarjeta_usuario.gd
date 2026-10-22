extends Button

@onready var texture_rect: TextureRect = $MarginContainer/VBoxContainer/TextureRect
@onready var nombre_usuario: Label = $MarginContainer/VBoxContainer/NombreUsuario
@onready var cantidad_monedas: Label = $MarginContainer/VBoxContainer/CantidadMonedas

var actual_user_id: int
const ICON = preload("uid://bh1byf0odu58h")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")

func setup_elementos(user: Game.UserData) -> void:
	if user.icono == "":
		texture_rect.texture = ICON
	else:
		var textura_icono: Texture2D = load(user.icono) as Texture2D
		texture_rect.texture = textura_icono
	actual_user_id = user.id
	nombre_usuario.text = user.name
	cantidad_monedas.text = "$" + str(user.monedas)

func _ready() -> void:
	if get_index() == 1:
		grab_focus()

func _on_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.mensaje_bienvenida_mostrado = false
	Game.current_user_id = actual_user_id
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

extends Button

@onready var ícono: TextureRect = $MarginContainer/VBoxContainer/Ícono
@onready var descripción: Label = $MarginContainer/VBoxContainer/Descripción
@onready var precio: Label = $MarginContainer/VBoxContainer/Precio
const ICON = preload("uid://bh1byf0odu58h")

var user: Game.UserData = Game.get_current_user()
var id_elemento: int
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")

signal sin_plata(mensaje: String)

func _ready() -> void:
	if get_index() == 0:
		grab_focus()

#func setup_elemento(datos_tienda: Dictionary) -> void:
	#ícono.texture = ICON
	#descripción.text = datos_tienda["descripcion"]
	#precio.text = datos_tienda["precio"]
	#if datos_tienda["precio"] == "Comprado":
		#precio.add_theme_color_override("font_color", Color.CHARTREUSE)
	#else:
		#precio.add_theme_color_override("font_color", Color.ALICE_BLUE)

func setup_elemento_2(datos_tienda: SkinData) -> void:
	ícono.texture = datos_tienda.icono
	descripción.text = datos_tienda.descripcion
	precio.text = "$%d" % datos_tienda.precio
	id_elemento = datos_tienda.id
	if datos_tienda.id in user.skins_id:
		precio.add_theme_color_override("font_color", Color.CHARTREUSE)
		precio.text = "Comprado"
	else:
		precio.add_theme_color_override("font_color", Color.ALICE_BLUE)

func setup_precio() -> void:
	precio.add_theme_color_override("font_color", Color.CHARTREUSE)
	precio.text = "Comprado"

func _on_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var dinero_user: int = user.monedas
	var precio_limpio: int = precio.text.trim_prefix("$").to_int()
	if id_elemento in user.skins_id:
		sin_plata.emit("Ya compraste este elemento")
	else:
		if dinero_user >= precio_limpio:
			Game.comprar("Skin", id_elemento, precio_limpio, user)
			setup_precio()
			#print("Se compró")
		else:
			sin_plata.emit("No tienes el dinero suficiente")
			#print("No hay plata :(")
	

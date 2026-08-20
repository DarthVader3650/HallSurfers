extends Button

@onready var ícono: TextureRect = $MarginContainer/VBoxContainer/Ícono
@onready var descripción: Label = $MarginContainer/VBoxContainer/Descripción
@onready var precio: Label = $MarginContainer/VBoxContainer/Precio
const ICON = preload("uid://bh1byf0odu58h")

func setup_elemento(datos_tienda: Dictionary) -> void:
	ícono.texture = ICON
	descripción.text = datos_tienda["descripcion"]
	precio.text = datos_tienda["precio"]
	if datos_tienda["precio"] == "Comprado":
		precio.add_theme_color_override("font_color", Color.CHARTREUSE)
	else:
		precio.add_theme_color_override("font_color", Color.ALICE_BLUE)

func setup_elemento_2(datos_tienda: SkinData) -> void:
	ícono.texture = datos_tienda.icono
	descripción.text = datos_tienda.descripcion
	precio.text = "$%d" % datos_tienda.precio
	var user: Game.UserData = Game.get_current_user()
	if datos_tienda.id in user.skins_id:
		precio.add_theme_color_override("font_color", Color.CHARTREUSE)
		precio.text = "Comprado"
	else:
		precio.add_theme_color_override("font_color", Color.ALICE_BLUE)

func _ready() -> void:
	grab_focus()

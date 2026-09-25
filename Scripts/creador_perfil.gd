extends Control

@export var tarjetas_icono: PackedScene
@export var iconos: Array[Texture2D]

@onready var nombre_usuario: LineEdit = %NombreUsuario
@onready var aceptar_button: Button = %AceptarButton
@onready var color_favorito: ColorPickerButton = %ColorFavorito
@onready var iconos_container: GridContainer = %IconosContainer

var usuarios_actuales: int = Game.users_data.size()
var grupo_botones = ButtonGroup.new()
var nombre_archivo_icono: String

func _ready() -> void:
	nombre_usuario.placeholder_text = "Nombre"
	nombre_usuario.add_theme_color_override("font_placeholder_color", Color("dfdfdf99"))
	aceptar_button.text = "Aceptar"
	nombre_usuario.grab_focus()
	generar_lista_iconos()

func _on_aceptar_pressed() -> void:
	if not nombre_usuario.text.is_empty():
		aceptar_button.text = "Guardando..."
		var new_user: Game.UserData = Game.UserData.new()
		new_user.id = usuarios_actuales + 1
		new_user.name = nombre_usuario.text
		new_user.monedas = 0
		new_user.skins_id = []
		new_user.banners_id = []
		new_user.favorite_color = color_favorito.color
		new_user.icono = nombre_archivo_icono
		Game.users_data.push_back(new_user)
		Game.save_game()
		Game.current_user_id = new_user.id
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")
	else:
		nombre_usuario.placeholder_text = "Debes ingresar un nombre"
		nombre_usuario.add_theme_color_override("font_placeholder_color", Color(0.769, 0.0, 0.0, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/selector_usuarios.tscn")

func generar_lista_iconos() -> void:
	for i in range(0, 8):
		var nueva_tarjeta = tarjetas_icono.instantiate()
		iconos_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setear_imagen(iconos[i])
		nueva_tarjeta.button_group = grupo_botones
		nueva_tarjeta.icono_seleccionado.connect(_on_icono_seleccionado)

func _on_icono_seleccionado(nombre_archivo: String) -> void:
	print("Ícono elegido: ", nombre_archivo)
	nombre_archivo_icono = nombre_archivo
	# Aquí guardas el nombre en el perfil del jugador

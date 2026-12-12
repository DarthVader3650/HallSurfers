extends Control

@export var tarjetas_icono: PackedScene
@export var iconos: Array[Texture2D]
@export var tarjetas_colores: PackedScene

@onready var nombre_usuario: LineEdit = %NombreUsuario
@onready var aceptar_button: Button = %AceptarButton
@onready var iconos_container: GridContainer = %IconosContainer
@onready var colores_container: GridContainer = %ColoresContainer

var usuarios_actuales: int = Game.users_data.size()
var grupo_botones = ButtonGroup.new()
var grupo_colores = ButtonGroup.new()
var nombre_archivo_icono: String
var color_escogido: Color

var colores_arcoiris = [
	Color("#FF0000"), # Rojo
	Color("#FF7F00"), # Naranja
	Color("#FFFF00"), # Amarillo
	Color("#7FFF00"), # Amarillo-verdoso
	Color("#00FF00"), # Verde
	Color("#00FF7F"), # Verde azulado
	Color("#00FFFF"), # Cian
	Color("#0000FF"), # Azul
	Color("#4B0082"), # Índigo
	Color("#8B00FF")  # Violeta
]

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")

## Configura el campo de texto inicial, asigna el foco y pobla las grillas de avatares y colores.
func _ready() -> void:
	nombre_usuario.placeholder_text = "Nombre"
	nombre_usuario.add_theme_color_override("font_placeholder_color", Color("dfdfdf99"))
	aceptar_button.text = "Aceptar"
	nombre_usuario.grab_focus()
	generar_lista_iconos()
	generar_lista_colores()

## Valida que se haya ingresado un nombre; si es válido, crea la instancia `Game.UserData`,
## la guarda en disco, la establece como usuario activo y redirige al menú principal.
func _on_aceptar_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	if not nombre_usuario.text.is_empty():
		aceptar_button.text = "Guardando..."
		var new_user: Game.UserData = Game.UserData.new()
		new_user.id = usuarios_actuales + 1
		new_user.name = nombre_usuario.text
		new_user.monedas = 0
		new_user.skins_id = []
		new_user.banners_id = []
		new_user.favorite_color = color_escogido
		new_user.icono = nombre_archivo_icono
		new_user.sesiones_mensuales = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
		Game.users_data.push_back(new_user)
		Game.save_game()
		Game.current_user_id = new_user.id
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")
	else:
		nombre_usuario.placeholder_text = "Debes ingresar un nombre"
		nombre_usuario.add_theme_color_override("font_placeholder_color", Color(0.769, 0.0, 0.0, 1.0))

## Regresa a la pantalla de selección de usuarios al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/selector_usuarios.tscn")

## Instancia las primeras 8 tarjetas de avatares en la grilla y conecta su señal de selección.
func generar_lista_iconos() -> void:
	for i in range(0, 8):
		var nueva_tarjeta = tarjetas_icono.instantiate()
		iconos_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setear_imagen(iconos[i])
		nueva_tarjeta.button_group = grupo_botones
		nueva_tarjeta.icono_seleccionado.connect(_on_icono_seleccionado)

## Instancia las tarjetas de la paleta `colores_arcoiris` en la grilla y conecta su señal de selección.
func generar_lista_colores() -> void:
	for i in range(0, colores_arcoiris.size()):
		var nueva_tarjeta = tarjetas_colores.instantiate()
		colores_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setear_color(colores_arcoiris[i])
		nueva_tarjeta.button_group = grupo_colores
		nueva_tarjeta.color_seleccionado.connect(_on_color_seleccionado)

## Almacena el identificador de archivo del avatar seleccionado por el usuario.
func _on_icono_seleccionado(nombre_archivo: String) -> void:
	UiSound.reproducir(aceptar_sound)
	#print("Ícono elegido: ", nombre_archivo)
	nombre_archivo_icono = nombre_archivo

## Almacena el color elegido por el usuario para su perfil.
func _on_color_seleccionado(new_color: Color) -> void:
	UiSound.reproducir(aceptar_sound)
	#print("Color elegido: ", new_color)
	color_escogido = new_color

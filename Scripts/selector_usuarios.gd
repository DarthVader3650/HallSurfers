extends Control

var max_players_to_show: int = 2
var game_users: Array[Game.UserData] = Game.users_data

@export var tarjetas_usuario: PackedScene
@onready var tarjetas_big_container: GridContainer = $MarginContainer/ScrollContainer/TarjetasBigContainer
@onready var nuevo_perfil_2: Button = $MarginContainer/ScrollContainer/TarjetasBigContainer/NuevoPerfil2
@onready var scroll_container: ScrollContainer = $MarginContainer/ScrollContainer

var tarjetas_hijas: Array[Node]

func _ready() -> void:
	mostrar_usuarios_disponibles()
	tarjetas_hijas = tarjetas_big_container.get_children()
	tarjetas_hijas.pop_back()

func mostrar_usuarios_disponibles() -> void:
	for user in game_users:
		var nueva_tarjeta = tarjetas_usuario.instantiate()
		tarjetas_big_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elementos(user)
		tarjetas_big_container.move_child(nuevo_perfil_2, -1)
	scroll_container.get_v_scroll_bar().value = 0
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/configuracion.tscn")

func _on_nuevo_perfil_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/creador_perfil.tscn")

func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text == "":
		for h in tarjetas_hijas:
			h.visible = true
		return
		
	for h in tarjetas_hijas:
		if h is Button:
			var label = h.find_children("NombreUsuario", "Label", true, false)
			var nombre_usuario = label[0].text
			if nombre_usuario.to_lower().contains(new_text.to_lower()):
				h.visible = true
				#print("Coincidencia encontrada: ", nombre_usuario)
			else:
				h.visible = false

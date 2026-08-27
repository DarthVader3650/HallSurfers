extends Control

var max_players_to_show: int = 2
var game_users: Array[Game.UserData] = Game.users_data
@export var tarjetas_usuario: PackedScene
@onready var tarjetas_container: HBoxContainer = $TarjetasContainer
@onready var nuevo_perfil: Button = $TarjetasContainer/NuevoPerfil
@onready var tarjetas_big_container: GridContainer = $MarginContainer/ScrollContainer/TarjetasBigContainer
@onready var nuevo_perfil_2: Button = $MarginContainer/ScrollContainer/TarjetasBigContainer/NuevoPerfil2

func _ready() -> void:
	tarjetas_container.visible = true
	tarjetas_big_container.hide()
	mostrar_usuarios_disponibles()

func mostrar_usuarios_disponibles() -> void:
	if game_users.size() > max_players_to_show:
		tarjetas_container.hide()
		tarjetas_big_container.visible = true
		for user in game_users:
			var nueva_tarjeta = tarjetas_usuario.instantiate()
			tarjetas_big_container.add_child(nueva_tarjeta)
			nueva_tarjeta.setup_elementos(user)
			tarjetas_big_container.move_child(nuevo_perfil_2, -1)
	else:
		for user in game_users:
			var nueva_tarjeta = tarjetas_usuario.instantiate()
			tarjetas_container.add_child(nueva_tarjeta)
			nueva_tarjeta.setup_elementos(user)
			tarjetas_container.move_child(nuevo_perfil, -1)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _on_nuevo_perfil_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/creador_perfil.tscn")

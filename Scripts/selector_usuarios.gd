extends Control

var max_players_to_show: int = 2
var game_users: Array[Game.UserData] = Game.users_data
@export var tarjetas_usuario: PackedScene
@onready var tarjetas_big_container: GridContainer = $MarginContainer/ScrollContainer/TarjetasBigContainer
@onready var nuevo_perfil_2: Button = $MarginContainer/ScrollContainer/TarjetasBigContainer/NuevoPerfil2
@onready var scroll_container: ScrollContainer = $MarginContainer/ScrollContainer

func _ready() -> void:
	mostrar_usuarios_disponibles()

func mostrar_usuarios_disponibles() -> void:
	for user in game_users:
		var nueva_tarjeta = tarjetas_usuario.instantiate()
		tarjetas_big_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elementos(user)
		tarjetas_big_container.move_child(nuevo_perfil_2, -1)
	scroll_container.get_v_scroll_bar().value = 0
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _on_nuevo_perfil_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/creador_perfil.tscn")

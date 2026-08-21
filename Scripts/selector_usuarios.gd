extends Control

var game_users: Array[Game.UserData] = Game.users_data
@export var tarjetas_usuario: PackedScene
@onready var tarjetas_container: HBoxContainer = $TarjetasContainer
@onready var nuevo_perfil: Button = $TarjetasContainer/NuevoPerfil

func _ready() -> void:
	mostrar_usuarios_disponibles()

func mostrar_usuarios_disponibles() -> void:
	for user in game_users:
		var nueva_tarjeta = tarjetas_usuario.instantiate()
		tarjetas_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elementos(user)
		tarjetas_container.move_child(nuevo_perfil, -1)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _on_nuevo_perfil_pressed() -> void:
	Game.current_user_id = 0
	get_tree().change_scene_to_file("res://UI/menu.tscn")

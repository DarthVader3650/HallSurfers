extends Control

@export var filas: PackedScene
@onready var leaderboard: VBoxContainer = %Leaderboard

var lista_usuarios: Array[Game.UserData] = Game.users_data

func _ready() -> void:
	añadir_fila()

func añadir_fila() -> void:
	for user in lista_usuarios:
		var fila = filas.instantiate()
		leaderboard.add_child(fila)
		fila.set_data(user.id, user.name, 1000, user.id + 1)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

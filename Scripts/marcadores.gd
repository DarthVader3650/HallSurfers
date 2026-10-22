extends Control

@export var filas: PackedScene
@onready var leaderboard: VBoxContainer = %Leaderboard

var lista_usuarios: Array[Game.UserData] = Game.users_data
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

func _ready() -> void:
	añadir_fila()

func añadir_fila() -> void:
	var usuarios_con_record = lista_usuarios.filter(func (user: Game.UserData) -> bool: return (user.mejor_puntuacion != 0))
	usuarios_con_record.sort_custom(func (a, b): return a.mejor_puntuacion > b.mejor_puntuacion)
	for user in usuarios_con_record:
		var fila = filas.instantiate()
		leaderboard.add_child(fila)
		fila.set_data(user.id, user.name, user.mejor_puntuacion, user.partidas_totales)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

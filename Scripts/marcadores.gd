extends Control

@export var filas: PackedScene
@onready var leaderboard: VBoxContainer = %Leaderboard

var lista_usuarios: Array[Game.UserData] = Game.users_data
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Pobla la tabla de clasificación al cargar la escena.
func _ready() -> void:
	añadir_fila()

## Filtra los usuarios con puntuación mayor a cero, los ordena de mayor a menor
## según su `mejor_puntuacion` e instancia una fila por cada uno en el contenedor.
func añadir_fila() -> void:
	var usuarios_con_record = lista_usuarios.filter(func (user: Game.UserData) -> bool: return (user.mejor_puntuacion != 0))
	usuarios_con_record.sort_custom(func (a, b): return a.mejor_puntuacion > b.mejor_puntuacion)
	for user in usuarios_con_record:
		var fila = filas.instantiate()
		leaderboard.add_child(fila)
		fila.set_data(user.id, user.name, user.mejor_puntuacion, user.partidas_totales)

## Regresa al menú principal al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

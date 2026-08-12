extends Control

@export var tarjeta_scene: PackedScene

@onready var grid_container: GridContainer = $MarginContainer/VBoxContainer/MainContent/ScrollDesafíos/GridContainer

var mis_desafios = [
	{
		"id": "desafio_01",
		"titulo": "Primeros pasos",
		"descripcion": "Completa el nivel 1",
		"categoria": "bronce",
		"completado": true
	},
	{
		"id": "desafio_02",
		"titulo": "Coleccionista",
		"descripcion": "Junta todas las monedas",
		"categoria": "oro",
		"completado": false
	},
	{
		"id": "desafio_03",
		"titulo": "Invencible",
		"descripcion": "Pasa el juego sin morir",
		"categoria": "platino",
		"completado": false
	}
]

func _ready() -> void:
	generar_lista_ui()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/menu.tscn")

func generar_lista_ui() -> void:
	for datos in mis_desafios:
		var nueva_tarjeta = tarjeta_scene.instantiate()
		grid_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_desafio(datos)
		nueva_tarjeta.pressed.connect(_on_tarjeta_presionada.bind(datos))

func _on_tarjeta_presionada(datos_desafio: Dictionary) -> void:
	print("El jugador seleccionó el desafío: ", datos_desafio["titulo"])

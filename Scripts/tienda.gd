extends Control

@export var tarjetas_tienda: PackedScene

@onready var tienda_container: GridContainer = $MarginContainer/VBoxContainer/MainContent/MarginContainer2/ScrollContainer/GridContainer

var skins_prueba = [
	{
		"id": "skin_01",
		"descripcion": "El Mago del Universo",
		"precio": "$900",
	},
	{
		"id": "skin_02",
		"descripcion": "Pedro",
		"precio": "Comprado",
	},
	{
		"id": "skin_03",
		"descripcion": "Juan",
		"precio": "$1500",
	},
	{
		"id": "skin_04",
		"descripcion": "Diego",
		"precio": "Comprado",
	},
]

func _ready() -> void:
	generar_lista_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/menu.tscn")
	
func generar_lista_ui() -> void:
	for datos in skins_prueba:
		var nueva_tarjeta = tarjetas_tienda.instantiate()
		tienda_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elemento(datos)

extends Control

@export var tarjeta_scene: PackedScene
@export var desafios_data: Array[DesafioData]
@onready var label_diamante: Label = %LabelDiamante
@onready var label_oro: Label = %LabelOro
@onready var label_plata: Label = $MarginContainer/VBoxContainer/MainContent/MarginContainer/SideBar/PCPlata/Plata/LabelPlata
@onready var label_bronce: Label = $MarginContainer/VBoxContainer/MainContent/MarginContainer/SideBar/PCBronce/Bronce/LabelBronce
@onready var progreso_trofeos: ProgressBar = %ProgresoTrofeos

@onready var desafios_container: GridContainer = %DesafiosContainer

func _ready() -> void:
	generar_lista_ui()
	contar_trofeos(desafios_data)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

func generar_lista_ui() -> void:
	for datos in desafios_data:
		var nueva_tarjeta = tarjeta_scene.instantiate()
		desafios_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_desafios(datos)

func contar_trofeos(lista: Array[DesafioData]) -> void:
	var contador_diamond: int = 0
	var contador_oro: int = 0
	var contador_plata: int = 0
	var contador_bronce: int = 0
	var contador_total: int = 0
	for desafio in lista:
		match desafio.categoria:
			"Diamante":
				contador_diamond += 1
			"Oro":
				contador_oro += 1
			"Plata":
				contador_plata += 1
			"Bronce":
				contador_bronce += 1
	label_diamante.text += " 0/%d" % contador_diamond
	label_oro.text += " 0/%d" % contador_oro
	label_plata.text += " 0/%d" % contador_plata
	label_bronce.text += " 0/%d" % contador_bronce
	contador_total += contador_diamond + contador_bronce + contador_oro + contador_plata
	progreso_trofeos.max_value = contador_total

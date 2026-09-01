extends Control

@export var tarjeta_scene: PackedScene
@export var desafios_data: Array[DesafioData]
@onready var label_diamante: Label = %LabelDiamante
@onready var label_oro: Label = %LabelOro
@onready var label_plata: Label = $MarginContainer/VBoxContainer/MainContent/MarginContainer/SideBar/PCPlata/Plata/LabelPlata
@onready var label_bronce: Label = $MarginContainer/VBoxContainer/MainContent/MarginContainer/SideBar/PCBronce/Bronce/LabelBronce
@onready var progreso_trofeos: ProgressBar = %ProgresoTrofeos

@onready var desafios_container: GridContainer = %DesafiosContainer

const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
var user: Game.UserData = Game.get_current_user()

func _ready() -> void:
	generar_lista_ui()
	contar_trofeos(desafios_data)
	progreso_trofeos.value = user.desafios.filter(func (desafio: Game.Desafio) -> bool: return desafio.completado).size()
	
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
			Game.Category.DIAMANTE:
				contador_diamond += 1
			Game.Category.ORO:
				contador_oro += 1
			Game.Category.PLATA:
				contador_plata += 1
			Game.Category.BRONCE:
				contador_bronce += 1
	label_diamante.text += " 0/%d" % contador_diamond
	label_oro.text += " 0/%d" % contador_oro
	label_plata.text += " 0/%d" % contador_plata
	label_bronce.text += " 0/%d" % contador_bronce
	contador_total += contador_diamond + contador_bronce + contador_oro + contador_plata
	progreso_trofeos.max_value = DESAFIO_DIAMANTE.max_valor

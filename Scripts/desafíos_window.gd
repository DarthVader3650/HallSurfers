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
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")
var user: Game.UserData = Game.get_current_user()

var diamante_user: int = 0
var oro_user: int = 0
var plata_user: int = 0
var bronce_user: int = 0

## Instancia las tarjetas de logros, calcula los totales desbloqueados por categoría
## y actualiza la barra global de progreso de trofeos.
func _ready() -> void:
	generar_lista_ui()
	contar_desafios_usuario(desafios_data, user)
	contar_trofeos(desafios_data)
	progreso_trofeos.value = user.desafios.filter(func (desafio: Game.Desafio) -> bool: return desafio.completado).size()
	
## Regresa al menú principal al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Instancia en la grilla una tarjeta por cada recurso presente en `desafios_data`.
func generar_lista_ui() -> void:
	for datos in desafios_data:
		var nueva_tarjeta = tarjeta_scene.instantiate()
		desafios_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_desafios(datos)

## Recorre los desafíos completados del usuario y suma cuántos pertenecen a cada categoría.
func contar_desafios_usuario(lista: Array[DesafioData], actual_user: Game.UserData) -> void:
	for desafio_user in actual_user.desafios:
		for d in lista:
			if d.id == desafio_user.id and desafio_user.completado == true:
				match d.categoria:
					0:
						diamante_user += 1
					1:
						oro_user += 1
					2:
						plata_user += 1
					3:
						bronce_user += 1

## Contabiliza el total de desafíos existentes por categoría y actualiza las etiquetas
## laterales con la proporción "obtenidos/totales" y el máximo de la barra de progreso.
func contar_trofeos(lista: Array[DesafioData]) -> void:
	var contador_diamond: int = 0
	var contador_oro: int = 0
	var contador_plata: int = 0
	var contador_bronce: int = 0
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
	label_diamante.text += " %d/%d" % [diamante_user, contador_diamond]
	label_oro.text += " %d/%d" % [oro_user, contador_oro]
	label_plata.text += " %d/%d" % [plata_user, contador_plata]
	label_bronce.text += " %d/%d" % [bronce_user, contador_bronce]
	progreso_trofeos.max_value = DESAFIO_DIAMANTE.max_valor

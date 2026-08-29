extends Button

@onready var ícono: TextureRect = $MarginContainer/HBoxContainer/Ícono
@onready var título: Label = $MarginContainer/HBoxContainer/VBoxContainer/Título
@onready var descripción: Label = $MarginContainer/HBoxContainer/VBoxContainer/Descripción
@onready var check: Label = $MarginContainer/HBoxContainer/Check

@export var platino: Texture2D
@export var oro: Texture2D
@export var plata: Texture2D
@export var bronce: Texture2D

func setup_desafios(datos_desafios: DesafioData) -> void:
	título.text = datos_desafios.titulo
	descripción.text = datos_desafios.descripcion
	match datos_desafios.categoria:
		"Diamante":
			ícono.texture = platino
		"Oro":
			ícono.texture = oro
		"Plata":
			ícono.texture = plata
		"Bronce":
			ícono.texture = bronce
	var esta_completado: bool = datos_desafios.estado
	check.visible = esta_completado

func _ready() -> void:
	grab_focus()

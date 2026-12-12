extends Button

@onready var ícono: TextureRect = $MarginContainer/HBoxContainer/Ícono
@onready var título: Label = $MarginContainer/HBoxContainer/VBoxContainer/Título
@onready var descripción: Label = $MarginContainer/HBoxContainer/VBoxContainer/Descripción
@onready var check: Label = $MarginContainer/HBoxContainer/Check
@onready var barra_progreso: ProgressBar = %BarraProgreso
@onready var label_progreso: Label = %LabelProgreso

@export var platino: Texture2D
@export var oro: Texture2D
@export var plata: Texture2D
@export var bronce: Texture2D

var user: Game.UserData = Game.get_current_user()

## Rellena la tarjeta con la definición del desafío (`DesafioData`) y cruza su ID
## con el historial del usuario para mostrar su progreso actual, medalla y estado de completado.
func setup_desafios(datos_desafios: DesafioData) -> void:
	var esta_completado: bool = false
	var progreso_desafio: int = 0
	if datos_desafios.max_valor != 0:
		barra_progreso.visible = true
	for desafio: Game.Desafio in user.desafios:
		if datos_desafios.id == desafio.id:
			progreso_desafio = desafio.progreso
			esta_completado = desafio.completado
	barra_progreso.max_value = datos_desafios.max_valor
	barra_progreso.value = progreso_desafio
	label_progreso.text = "%d/%d" % [progreso_desafio, datos_desafios.max_valor]
	título.text = datos_desafios.titulo
	descripción.text = datos_desafios.descripcion
	match datos_desafios.categoria:
		Game.Category.DIAMANTE:
			ícono.texture = platino
		Game.Category.ORO:
			ícono.texture = oro
		Game.Category.PLATA:
			ícono.texture = plata
		Game.Category.BRONCE:
			ícono.texture = bronce
	check.visible = esta_completado

## Oculta la barra de progreso por defecto y asigna el foco inicial si es la primera tarjeta.
func _ready() -> void:
	barra_progreso.hide()
	if get_index() == 0:
		grab_focus()

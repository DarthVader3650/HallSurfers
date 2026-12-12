extends HBoxContainer

@onready var id: Label = $ID
@onready var nombre: Label = $Nombre
@onready var puntuacion: Label = $Puntuacion
@onready var intentos: Label = $Intentos

## Rellena las columnas de la fila de clasificación con la posición, nombre, puntaje e intentos del jugador.
func set_data(data_id: int, data_nombre: String, data_puntuacion: int, data_intentos: int) -> void:
	id.text = str(data_id)
	nombre.text = data_nombre
	puntuacion.text = str(data_puntuacion)
	intentos.text = str(data_intentos)

extends Button

var data_partida: Game.SesionData

func _ready() -> void:
	pass

## Emite la señal global de selección enviando los datos de la partida asociada.
func _on_pressed() -> void:
	GlobalSignal.boton_partida_click.emit(data_partida)

extends Button

var asistencia_anual
var año_boton

func _ready() -> void:
	pass

## Emite la señal global de selección enviando los datos mensuales y el año asignado.
func _on_pressed() -> void:
	GlobalSignal.boton_año_click.emit(asistencia_anual, año_boton)

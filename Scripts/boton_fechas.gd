extends Button

var ruta_sesion: String

## Si este botón es el primero dentro de su contenedor, le asigna el foco inicial para navegación.
func _ready() -> void:
	if get_index() == 0:
		grab_focus()

## Emite la señal global de selección enviando la ruta del archivo de sesión correspondiente.
func _on_pressed() -> void:
	GlobalSignal.boton_sesion_click.emit(ruta_sesion)

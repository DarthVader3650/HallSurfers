extends Button

var ruta_sesion: String

func _ready() -> void:
	if get_index() == 0:
		grab_focus()

func _on_pressed() -> void:
	GlobalSignal.boton_sesion_click.emit(ruta_sesion)

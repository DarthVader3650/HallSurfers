extends Button

var ruta_sesion: String

func _ready() -> void:
	pass

func _on_pressed() -> void:
	GlobalSignal.boton_sesion_click.emit(ruta_sesion)

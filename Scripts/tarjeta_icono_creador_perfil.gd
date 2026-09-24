extends Button

signal icono_seleccionado(nombre_imagen: String)

@onready var icono_tarjeta: TextureRect = %IconoTarjeta

var nombre_archivo: String

func setear_imagen(imagen: Texture2D) -> void:
	icono_tarjeta.texture = imagen
	nombre_archivo = imagen.resource_path

func _on_pressed() -> void:
	icono_seleccionado.emit(nombre_archivo)

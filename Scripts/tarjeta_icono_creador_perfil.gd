extends Button

signal icono_seleccionado(nombre_imagen: String)

@onready var icono_tarjeta: TextureRect = %IconoTarjeta

var nombre_archivo: String

## Asigna la textura visual del avatar y guarda su ruta de recurso para persistirla en el perfil.
func setear_imagen(imagen: Texture2D) -> void:
	icono_tarjeta.texture = imagen
	nombre_archivo = imagen.resource_path

## Emite la señal `icono_seleccionado` con la ruta del archivo cuando la tarjeta queda seleccionada.
func _on_toggled(toggled_on: bool) -> void:
	if toggled_on == true:
		icono_seleccionado.emit(nombre_archivo)
	else:
		print("No se seleccionó")

extends HSlider

@onready var grados: Label = $Grados

## Conecta las señales de cambio de valor y redimensionamiento para mantener
## la etiqueta numérica sincronizada con el desplazador (grabber) del slider.
func _ready() -> void:
	value_changed.connect(_on_value_changed)
	resized.connect(_actualizar_posicion_label)
	_actualizar_posicion_label()

## Actualiza el texto de la etiqueta con el valor redondeado en grados y reposiciona el Label.
func _on_value_changed(nuevo_valor: float) -> void:
	grados.text = str(round(nuevo_valor)) + "°"
	_actualizar_posicion_label()

## Calcula la coordenada X central del icono grabber dentro del recorrido útil del HSlider
## y centra horizontalmente la etiqueta `grados` sobre él.
func _actualizar_posicion_label() -> void:
	var porcentaje: float = (value - min_value) / (max_value - min_value)
	var grabber_icon = get_theme_icon("grabber")
	var ancho_grabber: float = grabber_icon.get_width() if grabber_icon else 16
	var recorrido_util: float = size.x - ancho_grabber
	var x_centro_grabber: float = (ancho_grabber / 2.0) + (recorrido_util * porcentaje)
	grados.position.x = x_centro_grabber - (grados.size.x / 2.0)

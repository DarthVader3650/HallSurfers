extends Button

signal color_seleccionado

var color_del_fondo: Color

func setear_color(nuevo_color: Color) -> void:
	color_del_fondo = nuevo_color
	cambiar_color_style(nuevo_color, "normal")
	cambiar_color_style(nuevo_color, "hover")
	cambiar_color_style(nuevo_color, "focus")
	cambiar_color_style(nuevo_color, "pressed")

func cambiar_color_style(new_color: Color, tipo_de_estilo: String) -> void:
	var estilo = self.get_theme_stylebox(tipo_de_estilo).duplicate()
	estilo.bg_color = new_color
	self.add_theme_stylebox_override(tipo_de_estilo, estilo)

func _on_toggled(toggled_on: bool) -> void:
	if toggled_on == true:
		color_seleccionado.emit(color_del_fondo)
	else:
		print("No se seleccionó")

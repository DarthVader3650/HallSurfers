extends Control
class_name EjeYFijo

var y_min := -80.0
var y_max := 80.0
var margen_arriba := 94.0   # calibrar a ojo
var margen_abajo := 72.0    # calibrar a ojo
var cantidad_ticks := 8
var tamano_fuente := 14

func configurar(minimo: float, maximo: float) -> void:
	y_min = minimo
	y_max = maximo
	queue_redraw()

func _draw() -> void:
	var fuente := get_theme_default_font()
	var alto_util := size.y - margen_arriba - margen_abajo
	for i in cantidad_ticks + 1:
		var t := float(i) / cantidad_ticks
		var valor := lerpf(y_min, y_max, t)
		var y := margen_arriba + (1.0 - t) * alto_util
		draw_line(Vector2(size.x - 6, y), Vector2(size.x, y), Color.WHITE)
		var texto := "%.1f" % valor
		var ancho := fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano_fuente).x
		draw_string(fuente, Vector2(size.x - 10 - ancho, y + tamano_fuente * 0.35),
				texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano_fuente)

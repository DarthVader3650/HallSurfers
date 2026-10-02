extends Control

@onready var line: Line2D = $MarginContainer/Line
@onready var line_2: Line2D = $MarginContainer/Line2

var tamaño_pantalla: Vector2
var posicion_cero: Vector2
var posicion_final_x: Vector2
var eje_x: PackedVector2Array
var arreglo_random: Array = [6.8, 6.98, 6.72, 12.0, 7.38, 64.53, 13.22, 12.55, 9.5, 10.36, 7.42, 5.33, 4.73, 8.42, 7.87, 7.47, 7.95, 7.1, 9.12, 7.62, 7.5, 6.56, 7.17, 7.71, 10.71, 5.36, 0.84, 1.67, 23.65, 35.35, 13.07, 13.4, 13.12, 11.7, 14.47, 9.36, 12.78, 11.58, 10.05, 61.54, 15.09, 19.04, 15.13, 18.41, 15.82, 30.28, 45.25, 12.84, 15.9, 13.17, 12.66, 11.57, 10.81, 13.78, 12.33, 12.07, 51.35, 22.48, 19.86, 19.26, 17.91, 16.39, 13.9, 13.64, 15.39, 10.89, 12.87, 12.46, 11.94, 14.49, 15.12, 44.94, 27.27, 19.6, 12.98, 12.51, 9.59, 12.22, 12.31, 6.28, 7.34, 56.19, 0.73, 11.93, 35.38, 7.93, 56.96, 12.47, 11.93, 12.27, 12.18, 12.15, 12.47, 14.6, 13.12, 12.04]

func _ready() -> void:
	tamaño_pantalla = get_viewport().get_visible_rect().size
	print(tamaño_pantalla.y)
	var valor_mas_pequeño = arreglo_random.min()
	posicion_cero = Vector2(25, tamaño_pantalla.y/2 + valor_mas_pequeño)
	posicion_final_x = Vector2(arreglo_random.size()*2 + 25, tamaño_pantalla.y/2 + valor_mas_pequeño)
	eje_x.append(posicion_cero)
	eje_x.append(posicion_final_x)
	line_2.points = eje_x
	var arreglo_grados_tiempo = add_time(arreglo_random)
	line.points = arreglo_grados_tiempo
	line.position.y = tamaño_pantalla.y/2 + 100
	line.position.x += 25

func add_time(arreglo_grados: Array) -> PackedVector2Array:
	var nuevo_arreglo: PackedVector2Array
	for i in range(arreglo_grados.size()):
		nuevo_arreglo.append(Vector2(arreglo_grados[i], i*2))
	return nuevo_arreglo

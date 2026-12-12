extends ScrollContainer

var user: Game.UserData = Game.get_current_user()
var fecha = Time.get_date_string_from_system()
var arreglo_grados: Array = Game.arreglo_grados_partida
var arreglo_rotaciones: Array = Game.arreglo_rotaciones_partida
var arreglo_rotaciones_grados_der: Array = Game.arreglo_grados_rotaciones_partida_right
var arreglo_rotaciones_grados_izq: Array = Game.arreglo_grados_rotaciones_partida_left
@onready var estadisticas_plot: TauPlot = $EstadisticasPlot
@onready var estadisticas_grados: TauPlot = $EstadisticasGrados
@onready var estadisticas_rotaciones: TauPlot = $EstadisticasRotaciones
@onready var estadisticas_rotaciones_grados: TauPlot = $EstadisticasRotacionesGrados
@onready var atras: Button = %Atras
@onready var siguiente: Button = %Siguiente
@onready var mensaje: Label = %Mensaje
var grafico_actual: int
var grados_generado := false
var rotaciones_generado := false
var rotaciones_grados_generado := false
var nivel_del_grafico: String

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Inicializa la vista de estadísticas históricas: obtiene el nombre del nivel, redimensiona
## los contenedores de gráficos y renderiza el gráfico principal combinado.
func _ready() -> void:
	MenuMusic.stop()
	setear_nivel_escogido(Game.nivel_escogido)
	adaptar_tamaño_grafico(arreglo_grados, arreglo_rotaciones, estadisticas_grados)
	adaptar_tamaño_grafico(arreglo_grados, arreglo_rotaciones, estadisticas_plot)
	adaptar_tamaño_grafico(arreglo_grados, arreglo_rotaciones, estadisticas_rotaciones)
	adaptar_tamaño_grafico(arreglo_rotaciones_grados_der, arreglo_rotaciones_grados_izq, estadisticas_rotaciones_grados)
	await get_tree().process_frame
	#var nombre_ruta = "user://users_sessions/%d/data_%s.json" % [user.id, fecha]
	#var datos = Game.cargar_json(nombre_ruta)
	#if datos == null:
		#siguiente.disabled = true
		#arreglo_grados = []
		#arreglo_rotaciones = []
		#var tween = create_tween()
		#tween.tween_property(mensaje, "modulate:a", 1.0, 2.5)\
			#.set_ease(Tween.EASE_OUT)\
			#.set_trans(Tween.TRANS_QUINT)
		#await tween.finished
		#return
	#return print(datos)
	grafico_actual = 0
	_setup_test_7()
	siguiente.grab_focus()

## Traduce el identificador numérico del nivel guardado en la sesión a una etiqueta legible
## para incluirla en los títulos de los gráficos.
func setear_nivel_escogido(nivel_elegido: float) -> void:
	if nivel_elegido == 0.0:
		nivel_del_grafico = "Pasillo infinito"
	else:
		nivel_del_grafico = "Nivel " + str(int(nivel_elegido))

## Calcula el ancho mínimo del nodo TauPlot en función de la serie más larga para permitir
## el desplazamiento horizontal cuando la sesión contiene muchas muestras.
func adaptar_tamaño_grafico(arreglo_1: Array, arreglo_2: Array, plot: TauPlot) -> void:
	var arreglo_mas_grande: Array
	if arreglo_1.size() > arreglo_2.size():
		arreglo_mas_grande.assign(arreglo_1)
	else:
		arreglo_mas_grande.assign(arreglo_2)
	var minimo_x: float = 900.0
	if arreglo_mas_grande.size()*10 > minimo_x:
		minimo_x = arreglo_mas_grande.size()*9
	plot.custom_minimum_size = Vector2(minimo_x, 578.0)

## Calcula la cantidad sugerida de marcas (ticks) en el eje X proporcional al total de muestras.
func adaptar_cantidad_marcas_eje_x(arreglo_eje_x: Array) -> int:
	var cantidad_marcas: int = int(arreglo_eje_x.size()/10)
	return cantidad_marcas

## Genera el arreglo del eje temporal (en segundos) multiplicando cada índice por el intervalo de muestreo.
func time_array(arreglo: Array, intervalo_tiempo: float) -> Array:
	var nuevo_arreglo: Array
	for i in range(arreglo.size()):
		nuevo_arreglo.append(i*intervalo_tiempo)
	return nuevo_arreglo

## Filtra los valores que alcanzan o superan el umbral terapéutico objetivo, reemplazando
## los inferiores por `NAN` para resaltar únicamente los puntos que cumplen la meta.
func destacar_valores(arreglo: Array, valor: float) -> Array:
	var nuevo_arreglo: Array = []
	nuevo_arreglo.resize(arreglo.size())
	for i in range(arreglo.size()):
		if arreglo[i] >= valor:
			nuevo_arreglo[i] = arreglo[i]
		else:
			nuevo_arreglo[i] = NAN
	return nuevo_arreglo

## Configura y dibuja un gráfico de línea continua con puntos circulares superpuestos en los valores
## que superan `valor_destacado`, habilitando tooltips interactivos al pasar el cursor.
func grafico_linea_con_puntos(p_plot: TauPlot, p_title: String, p_interpolation: TauLineConfig.InterpolationMode, arreglo_valores: Array, valor_destacado: float, nombre_serie: String) -> void:
	var series_names := PackedStringArray([nombre_serie, nombre_serie + " destacado"])
	var arreglo_tiempo = time_array(arreglo_valores, Game.tiempo_obtencion_valores)
	var x := PackedFloat64Array(arreglo_tiempo)
	var y_a := PackedFloat64Array(arreglo_valores)
	
	var arreglo_destacado: Array = destacar_valores(arreglo_valores, valor_destacado)
	var y_b := PackedFloat64Array(arreglo_destacado)
	
	var dataset := TauPlot.Dataset.make_shared_x_continuous(series_names, x, [y_a, y_b])
	
	p_plot.title = p_title
	
	var x_axis := TauAxisConfig.new()
	x_axis.title = "Tiempo (s)"
	x_axis.type = TauAxisConfig.Type.CONTINUOUS
	x_axis.scale = TauAxisConfig.Scale.LINEAR
	x_axis.tick_count_preferred = adaptar_cantidad_marcas_eje_x(arreglo_valores)
	x_axis.domain_padding_mode = TauAxisConfig.DomainPaddingMode.DATA_UNITS
	x_axis.domain_padding_min = 0.0
	x_axis.domain_padding_max = 0.0

	var y_axis := TauAxisConfig.new()
	y_axis.title = nombre_serie
	y_axis.type = TauAxisConfig.Type.CONTINUOUS
	y_axis.scale = TauAxisConfig.Scale.LINEAR
	y_axis.tick_count_preferred = 10
	y_axis.overlap_strategy = TauAxisConfig.OverlapStrategy.NONE
	
	var line_config := TauLineConfig.new()
	line_config.mode = TauLineConfig.LineMode.INDEPENDENT
	line_config.interpolation_modes = [p_interpolation]
	line_config.style.dash_lengths_px = []
	line_config.style.line_widths_px = [2.0]
	
	var scatter_config := TauScatterConfig.new()
	scatter_config.style.marker_shapes = [TauScatterStyle.MarkerShape.CIRCLE]
	
	var pane := TauPaneConfig.new()
	pane.y_left_axis = y_axis
	pane.overlays = [line_config, scatter_config]

	var config := TauXYConfig.new()
	config.x_axis = x_axis
	config.panes = [pane]

	var sb_a := TauXYSeriesBinding.new()
	sb_a.series_id = dataset.get_series_id_by_index(0)
	sb_a.overlay_type = TauXYSeriesBinding.PaneOverlayType.LINE
	sb_a.y_axis_id = TauPlot.AxisId.LEFT
	
	var sb_b := TauXYSeriesBinding.new()
	sb_b.series_id = dataset.get_series_id_by_index(1)
	sb_b.overlay_type = TauXYSeriesBinding.PaneOverlayType.SCATTER
	sb_b.y_axis_id = TauPlot.AxisId.LEFT
	sb_b.show_in_legend = false
	
	var bindings: Array[TauXYSeriesBinding] = [sb_a, sb_b]

	p_plot.plot_xy(dataset, config, bindings)
	
	var hover := TauHoverConfig.new()
	hover.tooltip_precision_digits = 4
	
	p_plot.hover_config = hover
	p_plot.hover_enabled = true
	
	hover.format_tooltip_text = func(hits: Array[TauPlot.SampleHit]) -> String:
		return "Tiempo: (%.1f)\n%s: %.2f" % [hits[0].x_value, hits[0].series_name, hits[0].y_raw_value]
	

## Configura y dibuja un gráfico comparativo de dos series continuas que comparten el mismo eje X temporal.
func make_shared_x_continuous_plot(p_plot: TauPlot, p_title: String, p_interpolation: TauLineConfig.InterpolationMode, p_series_a_dash_px: int, arreglo_valores_1: Array, arreglo_valores_2: Array, nombre_etiquetas: PackedStringArray) -> void:
	var series_names = nombre_etiquetas
	var arreglo_tiempo = time_array(arreglo_valores_1, Game.tiempo_obtencion_valores)
	var x := PackedFloat64Array(arreglo_tiempo)
	var y_a := PackedFloat64Array(arreglo_valores_1)
	var y_b := PackedFloat64Array(arreglo_valores_2)

	var dataset := TauPlot.Dataset.make_shared_x_continuous(series_names, x, [y_a, y_b])

	p_plot.title = p_title

	var x_axis := TauAxisConfig.new()
	x_axis.title = "Tiempo (s)"
	x_axis.type = TauAxisConfig.Type.CONTINUOUS
	x_axis.scale = TauAxisConfig.Scale.LINEAR
	x_axis.tick_count_preferred = adaptar_cantidad_marcas_eje_x(arreglo_valores_1)
	x_axis.domain_padding_mode = TauAxisConfig.DomainPaddingMode.DATA_UNITS
	x_axis.domain_padding_min = 0.0
	x_axis.domain_padding_max = 0.0

	var y_axis := TauAxisConfig.new()
	y_axis.type = TauAxisConfig.Type.CONTINUOUS
	y_axis.scale = TauAxisConfig.Scale.LINEAR
	y_axis.tick_count_preferred = 10
	y_axis.overlap_strategy = TauAxisConfig.OverlapStrategy.NONE

	var line_config := TauLineConfig.new()
	line_config.mode = TauLineConfig.LineMode.INDEPENDENT
	line_config.interpolation_modes = [p_interpolation]
	line_config.style.dash_lengths_px = [p_series_a_dash_px, 0]
	
	var pane := TauPaneConfig.new()
	pane.y_left_axis = y_axis
	pane.overlays = [line_config]

	var config := TauXYConfig.new()
	config.x_axis = x_axis
	config.panes = [pane]

	var sb_a := TauXYSeriesBinding.new()
	sb_a.series_id = dataset.get_series_id_by_index(0)
	sb_a.overlay_type = TauXYSeriesBinding.PaneOverlayType.LINE
	sb_a.y_axis_id = TauPlot.AxisId.LEFT

	var sb_b := TauXYSeriesBinding.new()
	sb_b.series_id = dataset.get_series_id_by_index(1)
	sb_b.overlay_type = TauXYSeriesBinding.PaneOverlayType.LINE
	sb_b.y_axis_id = TauPlot.AxisId.LEFT

	var bindings: Array[TauXYSeriesBinding] = [sb_a, sb_b]

	p_plot.plot_xy(dataset, config, bindings)
	
## Inicializa el gráfico comparativo principal entre ángulos de flexo-extensión y velocidad angular
## incluyendo el nombre del nivel en el título.
func _setup_test_7() -> void:
	var nombres_de_equiquetas := PackedStringArray(["Grado (extensión/flexión)", "Velocidad angular (interna/externa)"])
	make_shared_x_continuous_plot(estadisticas_plot, "Estadísticas Partida - " + nivel_del_grafico, TauLineConfig.InterpolationMode.SMOOTH_MONOTONE, 2, arreglo_grados, arreglo_rotaciones, nombres_de_equiquetas)

## Inicializa el gráfico comparativo de ángulos registrados en ambos Joy-Con durante las esquivas.
func _setup_grados_rotacion() -> void:
	var nombre_de_etiquetas_2 := PackedStringArray(["Grados joy-con izquierdo", "Grados joy-con derecho"])
	make_shared_x_continuous_plot(estadisticas_rotaciones_grados, "Estadisticas grados al equivar - " + nivel_del_grafico, TauLineConfig.InterpolationMode.SMOOTH_MONOTONE, 2, arreglo_rotaciones_grados_izq, arreglo_rotaciones_grados_der, nombre_de_etiquetas_2)

## Retrocede al gráfico anterior en el carrusel y actualiza la visibilidad y foco de los botones.
func _on_atras_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	grafico_actual -= 1
	if grafico_actual == 2:
		siguiente.visible = true
		estadisticas_rotaciones_grados.visible = false
		estadisticas_rotaciones.visible = true
		siguiente.grab_focus()
	if grafico_actual == 1:
		estadisticas_rotaciones.visible = false
		estadisticas_grados.visible = true
		siguiente.grab_focus()
	if grafico_actual == 0:
		atras.visible = false
		estadisticas_plot.visible = true
		estadisticas_grados.visible = false
		siguiente.grab_focus()

## Avanza al siguiente gráfico en el carrusel, generándolo bajo demanda la primera vez que se visita.
func _on_siguiente_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	grafico_actual += 1
	if grafico_actual == 1:
		estadisticas_plot.visible = false
		estadisticas_grados.visible = true
		atras.visible = true
		atras.grab_focus()
		if not grados_generado:
			await get_tree().process_frame
			grafico_linea_con_puntos(estadisticas_grados, "Estadísticas Grados (extensión/flexión) - " + nivel_del_grafico, TauLineConfig.InterpolationMode.SMOOTH_MONOTONE, arreglo_grados, Game.grado_de_flexion, "Grados")
			grados_generado = true
	if grafico_actual == 2:
		estadisticas_grados.visible = false
		estadisticas_rotaciones.visible = true
		atras.grab_focus()
		if not rotaciones_generado:
			await get_tree().process_frame
			grafico_linea_con_puntos(estadisticas_rotaciones, "Estadísticas Rotaciones (interna/externa) - " + nivel_del_grafico, TauLineConfig.InterpolationMode.SMOOTH_MONOTONE, arreglo_rotaciones, Game.velocidad_rotacion, "Velocidad angular")
			rotaciones_generado = true
	if grafico_actual == 3:
		estadisticas_rotaciones.visible = false
		estadisticas_rotaciones_grados.visible = true
		siguiente.visible = false
		atras.grab_focus()
		if not rotaciones_grados_generado:
			await get_tree().process_frame
			_setup_grados_rotacion()
			rotaciones_grados_generado = true

## Regresa al listado de sesiones realizadas al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/sesiones_realizadas.tscn")

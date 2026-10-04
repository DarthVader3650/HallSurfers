extends CenterContainer

# Son arreglos con 168 elementos
var arreglo_grados: Array = [10.99, 15.2, 13.5, 11.81, 9.69, 13.61, 9.55, 7.55, 6.81, 9.42, 7.49, 6.49, 6.36, 6.03, 6.15, 5.53, 7.5, 6.55, 5.96, 5.97, 5.93, 10.71, 8.48, 7.99, 4.56, 7.04, 3.58, 4.3, 4.94, 7.5, 5.58, 4.59, 3.49, 3.13, 3.13, 5.23, 5.83, 4.59, 3.69, 59.84, 17.68, 1.31, 58.39, 9.91, 9.03, 8.84, 8.93, 8.93, 8.04, 7.3, 6.85, 6.86, 7.67, 10.63, 9.78, 10.17, 9.39, 12.81, 50.38, 17.77, 14.4, 8.97, 10.7, 11.69, 9.15, 14.39, 23.48, 12.91, 16.48, 12.11, 11.62, 9.96, 10.32, 44.82, 10.86, 5.36, 9.85, 7.77, 5.13, 12.19, 8.07, 5.85, 7.96, 50.2, 5.26, 36.09, 20.72, 11.11, 28.77, 29.67, 17.07, 18.14, 16.93, 15.61, 15.29, 13.91, 12.25, 11.64, 12.02, 11.74, 9.45, 10.42, 8.0, 15.22, 11.8, 12.01, 10.01, 11.17, 10.2, 8.4, 10.88, 14.0, 9.38, 10.16, 9.53, 9.37, 9.33, 9.14, 9.07, 11.63, 9.78, 12.47, 9.38, 9.44, 8.77, 9.28, 9.0, 12.97, 13.17, 8.36, 10.42, 9.51, 9.28, 9.54, 10.96, 10.56, 10.55, 10.11, 11.97, 11.06, 10.36, 10.61, 10.27, 10.4, 10.5, 10.4, 10.02, 9.71, 10.36, 16.38, 12.71, 12.11, 10.96, 10.44, 9.9, 12.78, 11.26, 11.36, 10.97, 10.09, 10.17, 10.49, 10.16, 10.7, 10.86, 10.37, 10.14, 10.67]
var arreglo_rotaciones: Array = [1.42, 0.28, 0.14, 1.2, 0.55, 0.43, 0.46, 0.36, 0.03, 0.56, 0.12, 0.0, 0.03, 0.06, 0.24, 0.01, 2.83, 0.26, 0.05, 0.03, 0.1, 0.06, 2.77, 0.09, 3.86, 0.1, 0.74, 0.01, 0.03, 0.23, 0.0, 0.43, 0.03, 0.03, 0.02, 3.98, 0.16, 0.05, 0.94, 0.26, 0.09, 0.03, 0.03, 0.11, 0.08, 0.01, 0.02, 0.08, 0.65, 0.08, 0.08, 0.06, 0.99, 0.16, 0.0, 2.01, 0.89, 0.19, 0.11, 0.1, 0.1, 0.98, 1.9, 1.14, 0.01, 0.52, 2.56, 1.22, 0.34, 1.82, 0.48, 0.57, 0.05, 0.02, 1.0, 3.58, 0.61, 2.82, 6.37, 0.43, 0.78, 0.88, 0.01, 0.2, 0.08, 0.24, 1.25, 1.51, 0.2, 0.2, 0.03, 0.06, 0.09, 0.02, 0.17, 1.17, 0.08, 0.01, 0.57, 2.24, 0.12, 0.06, 2.08, 0.69, 0.01, 0.05, 2.79, 0.3, 0.03, 3.03, 0.84, 0.04, 3.59, 0.31, 0.01, 0.03, 0.05, 0.01, 0.02, 0.46, 3.42, 0.06, 3.68, 0.12, 0.01, 0.03, 0.41, 0.39, 0.1, 0.73, 0.06, 0.05, 0.14, 3.28, 0.18, 0.01, 0.0, 2.6, 0.53, 0.11, 0.05, 0.37, 0.09, 0.02, 0.08, 0.08, 0.08, 0.0, 2.56, 2.51, 0.01, 2.84, 0.18, 0.06, 2.27, 1.71, 0.11, 0.14, 0.03, 0.09, 0.04, 0.06, 0.14, 0.01, 0.01, 0.01, 0.09, 0.06]
@onready var estadisticas_plot: TauPlot = $EstadisticasPlot

func _ready() -> void:
	_setup_test_7()

func make_shared_x_continuous_plot(p_plot: TauPlot, p_title: String, p_interpolation: TauLineConfig.InterpolationMode, p_series_a_dash_px: int) -> void:
	var series_names := PackedStringArray(["Grado", "Velocidad rotación"])
	var arreglo_tiempo = time_array(arreglo_grados, 0.5)
	var x := PackedFloat64Array(arreglo_tiempo)
	var y_a := PackedFloat64Array(arreglo_grados)
	var y_b := PackedFloat64Array(arreglo_rotaciones)

	var dataset := TauPlot.Dataset.make_shared_x_continuous(series_names, x, [y_a, y_b])

	p_plot.title = p_title

	var x_axis := TauAxisConfig.new()
	x_axis.type = TauAxisConfig.Type.CONTINUOUS
	x_axis.scale = TauAxisConfig.Scale.LINEAR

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
	
func _setup_test_7() -> void:
	make_shared_x_continuous_plot(estadisticas_plot, "Estadísticas Partida", TauLineConfig.InterpolationMode.SMOOTH_MONOTONE, 2)

func time_array(arreglo_grados: Array, intervalo_tiempo: float) -> Array:
	var nuevo_arreglo: Array
	for i in range(arreglo_grados.size()):
		nuevo_arreglo.append(i*intervalo_tiempo)
	return nuevo_arreglo

extends Control

@onready var titulo_año: Label = %TituloAño
@onready var grafico: TauPlot = %Grafico

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Detiene la música de menú, muestra el año seleccionado en el encabezado
## y genera el gráfico de barras de asistencia mensual.
func _ready() -> void:
	MenuMusic.stop()
	await get_tree().process_frame
	titulo_año.text = Game.año_asistencia
	await get_tree().process_frame
	_setup_test_1()

## Construye y renderiza en TauPlot un gráfico de barras categórico con los 12 meses del año
## y la cantidad de sesiones registradas en `Game.asistencia`.
func _setup_test_1() -> void:
	var series_names := PackedStringArray(["Asistencia"])
	var x := PackedStringArray(
		["Enero", 
		"Febrero", 
		"Marzo", 
		"Abril",
		"Mayo",
		"Junio",
		"Julio",
		"Agosto",
		"Septiembre",
		"Octubre",
		"Noviembre",
		"Diciembre"
		])
	var y_a := PackedFloat64Array(Game.asistencia)

	var dataset := TauPlot.Dataset.make_shared_x_categorical(series_names, x, [y_a])

	grafico.title = "Gráfico de asistencia"

	var x_axis := TauAxisConfig.new()
	x_axis.type = TauAxisConfig.Type.CATEGORICAL
	x_axis.overlap_strategy = TauAxisConfig.OverlapStrategy.SKIP_LABELS

	var left_axis := TauAxisConfig.new()
	left_axis.type = TauAxisConfig.Type.CONTINUOUS
	left_axis.scale = TauAxisConfig.Scale.LINEAR
	left_axis.include_zero_in_domain = true

	var bar_config := TauBarConfig.new()
	bar_config.mode = TauBarConfig.BarMode.GROUPED
	bar_config.bar_width_policy = TauBarConfig.BarWidthPolicy.CATEGORY_WIDTH_FRACTION
	bar_config.category_width_fraction = 0.5
	bar_config.intra_group_gap_fraction = 0.0

	var pane := TauPaneConfig.new()
	pane.y_left_axis = left_axis
	pane.overlays = [bar_config]

	var config := TauXYConfig.new()
	config.x_axis = x_axis
	config.panes = [pane]

	var sb_a := TauXYSeriesBinding.new()
	sb_a.series_id = dataset.get_series_id_by_index(0)
	sb_a.overlay_type = TauXYSeriesBinding.PaneOverlayType.BAR
	sb_a.y_axis_id = TauPlot.AxisId.LEFT
	#var color_buffer_a = TauPlot.VisualAttributes.ColorBuffer.new(x.size())
	#color_buffer_a.append_values([Color(0.0, 0.0, 1.0), Color(0.0, 0.0, 1.0)])
	#var visual_attributes_a := TauPlot.BarVisualAttributes.new()
	#visual_attributes_a.color_buffer = color_buffer_a
	#sb_a.visual_attributes = visual_attributes_a

	var bindings: Array[TauXYSeriesBinding] = [sb_a]

	grafico.plot_xy(dataset, config, bindings)

## Regresa a la pantalla de selección de años de asistencia al presionar "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/asistencia.tscn")

extends Control

@export var boton_año: PackedScene
@onready var buscador_años: LineEdit = %BuscadorAños
@onready var años_container: GridContainer = %AñosContainer
@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/MarginContainer/ScrollContainer

var user: Game.UserData = Game.get_current_user()
var años_hijos: Array[Node]

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Inicializa la escena: reproduce la música de fondo, carga y agrupa las sesiones
## del usuario por año, instancia los botones correspondientes y configura el foco inicial.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2025-11-26.ogg"))
	var json_sesiones = listar_archivos_sesiones(user.id)
	if not json_sesiones.is_empty():
		var sesiones_años_mes = años_sesiones(json_sesiones)
		for año in sesiones_años_mes:
			var nuevo_boton = boton_año.instantiate()
			años_container.add_child(nuevo_boton)
			nuevo_boton.text = año["año"]
			nuevo_boton.año_boton = año["año"]
			nuevo_boton.asistencia_anual = año["asistencia"]
		GlobalSignal.boton_año_click.connect(_on_boton_año_seleccionado)
		años_hijos = años_container.get_children()
		scroll_container.get_v_scroll_bar().value = 0
		años_container.get_child(0).grab_focus()

## Busca en el directorio local del usuario todos los archivos de sesión válidos ("data_*.json").
## Retorna un arreglo de pares con el formato: [ruta_completa, fecha_extraida_del_nombre].
func listar_archivos_sesiones(id_usuario: int) -> Array[Array]:
	var carpeta = "user://users_sessions/%d" % id_usuario
	if not DirAccess.dir_exists_absolute(carpeta):
		buscador_años.placeholder_text = "No hay asistencias registradas"
		return []
	var rutas: Array[Array] = []
	var nombres = Array(DirAccess.get_files_at(carpeta))
	nombres.sort()
	for nombre in nombres:
		if nombre.begins_with("data_") and nombre.ends_with(".json"):
			var fecha_texto = nombre.trim_prefix("data_").trim_suffix(".json")
			var data_final: Array[String] = [carpeta + "/" + nombre, fecha_texto]
			rutas.append(data_final)
	return rutas

## Agrupa las sesiones encontradas por año y contabiliza cuántas hubo en cada mes.
## Espera que la fecha de cada sesión tenga el formato "AAAA-MM...".
## Retorna una lista de diccionarios con estructura: {"año": String, "asistencia": Array[int]}.
func años_sesiones(sesiones: Array[Array]) -> Array[Dictionary]:
	var arreglo_años: Array[Dictionary] = []
	for ruta in sesiones:
		var año = ruta[1].substr(0, 4)
		var mes = ruta[1].substr(5, 2).to_int()
		if not (arreglo_años.any(func(a): return a["año"] == año)):
			var new_año := {
				"año": año,
				"asistencia": [0,0,0,0,0,0,0,0,0,0,0,0]
			}
			arreglo_años.append(new_año)
		var año_sesion = arreglo_años.filter(func(a): return a["año"] == año)
		año_sesion[0]["asistencia"][mes-1] += 1
	#print(arreglo_años)
	return arreglo_años

## Gestiona la entrada para regresar a la pantalla anterior al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/sesiones_realizadas.tscn")

## Callback conectado a la señal global al seleccionar un botón de año.
## Guarda los datos del año elegido en el singleton Game y cambia a la vista de gráfico.
func _on_boton_año_seleccionado(asistencia_mensual: Array, año: String) -> void:
	UiSound.reproducir(aceptar_sound)
	Game.asistencia.assign(asistencia_mensual)
	Game.año_asistencia = año
	get_tree().change_scene_to_file("res://UI/grafico_asistencia.tscn")

## Filtra dinámicamente la visibilidad de los botones de años según el texto ingresado
## en el buscador (sin distinguir entre mayúsculas y minúsculas).
func _on_buscador_años_text_changed(new_text: String) -> void:
	if not años_hijos.is_empty():
		if new_text == "":
			for f in años_hijos:
				f.visible = true
			return
		for f in años_hijos:
			if f is Button:
				var fecha_text = f.text
				if fecha_text.to_lower().contains(new_text.to_lower()):
					f.visible = true
				else:
					f.visible = false
	else:
		buscador_años.placeholder_text = "No hay asistencias registradas"

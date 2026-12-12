extends Control

@export var boton_fecha: PackedScene
@export var boton_partida: PackedScene
@onready var fechas_container: GridContainer = %FechasContainer
@onready var sesiones_container: GridContainer = %SesionesContainer
@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/MarginContainer/ScrollContainer
@onready var scroll_container_2: ScrollContainer = $MarginContainer/VBoxContainer/MarginContainer/ScrollContainer2
@onready var buscador: LineEdit = %Buscador
var user: Game.UserData = Game.get_current_user()
var fecha = Time.get_date_string_from_system()
var estado_escena: int
var partidas_mostradas: bool
var ultimo_boton_fechas: Control
var fechas_hijas: Array[Node]
var partidas_hijas: Array[Node]

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Carga los archivos de sesión del usuario, instancia un botón por cada fecha registrada
## indicando cuántas partidas contiene y restaura la vista de detalle si se vuelve desde un gráfico.
func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2025-11-26.ogg"))
	estado_escena = 0
	var json_sesiones = listar_archivos_sesiones(user.id)
	if not json_sesiones.is_empty():
		for ruta in json_sesiones:
			var sesiones = Game.cargar_json(ruta[0])
			if sesiones != null:
				var nuevo_boton = boton_fecha.instantiate()
				fechas_container.add_child(nuevo_boton)
				nuevo_boton.ruta_sesion = ruta[0]
				var fecha_formateada = formatear_fecha(ruta[1])
				if sesiones.size() == 1:
					nuevo_boton.text = fecha_formateada + "\n" + str(sesiones.size()) + " partida"
				else:
					nuevo_boton.text = fecha_formateada + "\n" + str(sesiones.size()) + " partidas"
				#print(ruta[1], " -> ", sesiones.size(), " sesiones")
		fechas_hijas = fechas_container.get_children()
		scroll_container.get_v_scroll_bar().value = 0
		GlobalSignal.boton_sesion_click.connect(_on_boton_seleccionado)
		GlobalSignal.boton_partida_click.connect(_on_boton_partida_seleccionado)
		if Game.boton_ruta:
			_on_boton_seleccionado(Game.boton_ruta)
			Game.boton_ruta = ""

## Convierte una fecha en formato ISO ("AAAA-MM-DD") al formato legible "DD/MM/AAAA".
func formatear_fecha(fecha_string: String) -> String:
	var partes = fecha_string.replace("/", "-").split("-")
	if partes.size() != 3:
		return fecha_string
	return "%s/%s/%s" % [partes[2], partes[1], partes[0]]

## Escanea la carpeta local del usuario buscando archivos `data_*.json` y retorna
## un arreglo ordenado de pares `[ruta_completa, fecha_extraida]`.
func listar_archivos_sesiones(id_usuario: int) -> Array[Array]:
	var carpeta = "user://users_sessions/%d" % id_usuario
	if not DirAccess.dir_exists_absolute(carpeta):
		buscador.placeholder_text = "No existen sesiones registradas"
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

## Extrae las cadenas de fecha a partir de una lista de nombres de archivo de sesión.
func obtener_fechas_rutas(arreglo_rutas: Array[String]) -> Array:
	var fechas = []
	for ruta in arreglo_rutas:
		var fecha_texto = ruta.trim_prefix("data_").trim_suffix(".json")
		fechas.append(fecha_texto)
	return fechas

## Gestiona el retroceso jerárquico (de partidas a fechas, o de fechas a vista de perfil)
## y el acceso directo a la pantalla de asistencia anual mediante la acción "asistencia".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		if estado_escena == 0:
			UiSound.reproducir(back_sound)
			get_tree().change_scene_to_file("res://UI/vista_perfil.tscn")
		elif estado_escena == 1:
			UiSound.reproducir(back_sound)
			scroll_container_2.hide()
			scroll_container.visible = true
			estado_escena -= 1
			if ultimo_boton_fechas:
				ultimo_boton_fechas.grab_focus()
	elif event.is_action_pressed("asistencia"):
		UiSound.reproducir(aceptar_sound)
		get_tree().change_scene_to_file("res://UI/asistencia.tscn")

## Carga todas las partidas contenidas en el archivo JSON de la fecha seleccionada,
## convierte sus marcas de tiempo Unix a hora local y pobla la segunda grilla de botones.
func _on_boton_seleccionado(ruta_boton: String) -> void:
	UiSound.reproducir(aceptar_sound)
	Game.boton_ruta = ruta_boton
	estado_escena += 1
	ultimo_boton_fechas = get_viewport().gui_get_focus_owner()
	scroll_container.hide()
	scroll_container_2.visible = true
	for hijo in sesiones_container.get_children():
		hijo.queue_free()
	await get_tree().process_frame
	var sesiones = Game.cargar_json(ruta_boton)
	for i in range(sesiones.size()):
		var sesion = sesiones[i]
		var tz := Time.get_time_zone_from_system()
		var local_time = sesion.fecha + tz.bias * 60
		var dt := Time.get_datetime_dict_from_unix_time(local_time)
		var fecha_boton_actual := "%02d/%02d/%d %02d:%02d:%02d" % [
			dt.day, dt.month, dt.year, dt.hour, dt.minute, dt.second
		]
		var nuevo_boton = boton_partida.instantiate()
		sesiones_container.add_child(nuevo_boton)
		nuevo_boton.text = "Partida %d \n %s" % [(i+1), fecha_boton_actual]
		nuevo_boton.data_partida = sesion
	await get_tree().process_frame
	partidas_hijas = sesiones_container.get_children()
	primer_boton_de(sesiones_container).grab_focus()

## Carga en `Game` los arreglos biométricos de la partida elegida y abre la escena de gráficos.
func _on_boton_partida_seleccionado(datos_partida: Game.SesionData) -> void:
	UiSound.reproducir(aceptar_sound)
	Game.arreglo_grados_partida.assign(datos_partida.grados_brazo)
	Game.arreglo_rotaciones_partida.assign(datos_partida.rotaciones_brazo)
	Game.arreglo_grados_rotaciones_partida_left.assign(datos_partida.rotaciones_grado_izq)
	Game.arreglo_grados_rotaciones_partida_right.assign(datos_partida.rotaciones_grado_der)
	Game.nivel_escogido = datos_partida.nivel
	get_tree().change_scene_to_file("res://UI/graficos_por_fecha.tscn")

## Retorna el primer nodo hijo dentro de un GridContainer para asignarle el foco.
func primer_boton_de(grid: GridContainer) -> Control:
	return grid.get_child(0)

## Filtra dinámicamente los botones visibles según el texto del buscador, operando
## sobre la lista de fechas (`estado_escena == 0`) o de partidas (`estado_escena == 1`).
func _on_buscador_text_changed(new_text: String) -> void:
	if not fechas_hijas.is_empty():
		if estado_escena == 0:
			if new_text == "":
				for f in fechas_hijas:
					f.visible = true
				return
			for f in fechas_hijas:
				if f is Button:
					var fecha_text = f.text
					if fecha_text.to_lower().contains(new_text.to_lower()):
						f.visible = true
						#print("Coincidencia encontrada: ", fecha_text)
					else:
						f.visible = false
		elif estado_escena == 1:
			if new_text == "":
				for f in partidas_hijas:
					f.visible = true
				return
			for f in partidas_hijas:
				if f is Button:
					var fecha_text = f.text
					if fecha_text.to_lower().contains(new_text.to_lower()):
						f.visible = true
						#print("Coincidencia encontrada: ", fecha_text)
					else:
						f.visible = false
	else:
		buscador.placeholder_text = "No existen sesiones registradas"

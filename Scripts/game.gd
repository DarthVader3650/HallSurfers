extends Node

const save_path = "user://data_users.json"
var users_data: Array[UserData]
var current_user_id: int
var player_speed: int
var cantidad_obstaculos: int
var nivel_volumen: int
var grado_de_flexion: int
var grado_de_rotacion: int
var grados_zona_reposo: int
var grados_zona_reposo_codo: int
var flexibilidad_en_grados: int
var velocidad_rotacion: int
var tiempo_sesion: float
var numero_intentos: int
var reintentos_jugador: int # Los reintentos que le tomó pasar un nivel.
var carriles_juego: Array[int] = [-3, 0, 3]
var cantidad_de_advertencias: int = 5
var tiempo_obtencion_valores: float = 0.1
var mensaje_bienvenida_mostrado: bool = false
var arreglo_de_grados: Array = []
var arreglo_de_rotaciones: Array = []
var arreglo_grados_rotaciones_left: Array = []
var arreglo_grados_rotaciones_right: Array = []
var arreglo_grados_partida: Array = []
var arreglo_rotaciones_partida: Array = []
var arreglo_grados_rotaciones_partida_left: Array = []
var arreglo_grados_rotaciones_partida_right: Array = []
var nivel_escogido: int
var cantidad_de_niveles: int = 2
var posicion_checkpoint: Vector3
var cantidad_de_choques: int
var boton_ruta: String
var asistencia: Array = []
var año_asistencia: String
var intro_juego_vista: bool = false
var valor_asignado_left_joy_con: int = 0
var valor_asignado_right_joy_con: int = 1
var mostrar_tutorial_controles: bool = true
const DESAFIO_DIAMANTE = preload("uid://cksmcctf3418l")
const ICON = preload("uid://bh1byf0odu58h")

enum Category {
	DIAMANTE,
	ORO, 
	PLATA,
	BRONCE
}

## Carga los datos persistidos desde disco e inicializa los valores clínicos
## y de jugabilidad por defecto al arrancar el singleton.
func _ready() -> void:
	load_game()
	player_speed = 10
	cantidad_obstaculos = 10
	grado_de_flexion = 45
	grado_de_rotacion = 30
	grados_zona_reposo = 20
	grados_zona_reposo_codo = 25
	flexibilidad_en_grados = 10
	tiempo_sesion = 30.0
	numero_intentos = 10
	reintentos_jugador = 0
	velocidad_rotacion = 2
	#current_user_id = 1
	#var user: UserData = UserData.new()
	#user.id = 1
	#user.name = "Juan"
	#user.monedas = 10000
	#user.skins_id = [1]
	#user.banners_id = [1]
	#users_data.push_back(user)
	#save_game()

## Modelo de datos que representa el perfil, inventario, estadísticas y logros de un jugador.
class UserData:
	signal change_monedas(value: int)
	var id: int
	var name: String = "COANIQUEM"
	var monedas: int = 0:
		set(value):
			monedas = value
			change_monedas.emit(value)
	var skins_id: Array[int]
	var banners_id: Array[int]
	var favorite_color: Color
	var desafios: Array[Desafio]
	var puntuacion_total: int
	var mejor_puntuacion: int
	var icono: String
	var sesiones_mensuales: Array[int]
	var partidas_totales: int
	var niveles_completados: Array[int]
	## Reconstruye una instancia `UserData` a partir de un diccionario deserializado desde JSON.
	static func from_dicc(dicc: Dictionary) -> UserData:
		var user_data = UserData.new()
		user_data.id = dicc.id
		user_data.name = dicc.name
		user_data.monedas = dicc.monedas
		user_data.skins_id.assign(dicc.skins_id)
		user_data.banners_id.assign(dicc.banners_id)
		user_data.favorite_color = Color(dicc.favorite_color if "favorite_color" in dicc else Color.BEIGE)
		user_data.desafios.assign(dicc.desafios.map(Desafio.from_dicc) if "desafios" in dicc else [])
		user_data.puntuacion_total = dicc.puntuacion_total if "puntuacion_total" in dicc else 0
		user_data.mejor_puntuacion = dicc.mejor_puntuacion if "mejor_puntuacion" in dicc else 0
		user_data.icono = dicc.icono if "icono" in dicc else ""
		user_data.sesiones_mensuales.assign(dicc.sesiones_mensuales if "sesiones_mensuales" in dicc else [])
		user_data.partidas_totales = dicc.partidas_totales if "partidas_totales" in dicc else 0
		user_data.niveles_completados.assign(dicc.niveles_completados if "niveles_completados" in dicc else [])
		return user_data
	## Serializa los atributos del perfil en un diccionario apto para almacenamiento JSON.
	func to_dicc() -> Dictionary:
		return {
			"id": id,
			"name": name,
			"monedas": monedas,
			"skins_id": skins_id,
			"banners_id": banners_id,
			"favorite_color": favorite_color.to_html(),
			"desafios": desafios.map(func (desafio: Desafio) -> Dictionary: return desafio.to_dicc()),
			"puntuacion_total": puntuacion_total,
			"mejor_puntuacion": mejor_puntuacion,
			"icono": icono,
			"sesiones_mensuales": sesiones_mensuales,
			"partidas_totales": partidas_totales,
			"niveles_completados": niveles_completados,
		}
	## Incrementa el progreso de un desafío específico, verifica si alcanzó su meta
	## y recalcula automáticamente el estado del trofeo Diamante global.
	func add_progreso(id_desafio: int, progress: int = 0, max_value: int = 0) -> void:
		var completados: int = 0
		var encontrado: bool = false
		
		for desafio in desafios:
			if id_desafio == desafio.id:
				desafio.progreso = clamp(desafio.progreso + progress, 0, max_value)
				desafio.completado = desafio.progreso >= max_value
				encontrado = true
				break
				
		if not encontrado:
			var new_desafio: Desafio = Desafio.new()
			new_desafio.id = id_desafio
			new_desafio.progreso = clamp(progress, 0, max_value)
			new_desafio.completado = new_desafio.progreso >= max_value
			desafios.append(new_desafio)
			
		for desafio in desafios:
			if desafio.completado:
				completados += 1
		var desafio_index: int = desafios.find_custom(func (desafio: Desafio) -> bool: return desafio.id == DESAFIO_DIAMANTE.id)
		var desafio_diamante: Desafio
		
		if desafio_index == -1:
			desafio_diamante = Desafio.new()
			desafio_diamante.id = DESAFIO_DIAMANTE.id
			desafio_diamante.progreso = DESAFIO_DIAMANTE.max_valor
			desafios.append(desafio_diamante)
		else:
			desafio_diamante = desafios[desafio_index]
			
		if completados >= DESAFIO_DIAMANTE.max_valor-1:
			desafio_diamante.completado = true
			desafio_diamante.progreso = DESAFIO_DIAMANTE.max_valor
		else:
			desafio_diamante.progreso = completados

## Lee el archivo `save_path` desde `user://` y reconstruye la lista `users_data`.
## Si el archivo no existe, lo crea vacío.
func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.WRITE)
		file.close()
		
	var file = FileAccess.open(save_path, FileAccess.READ)
	var array = JSON.parse_string(file.get_as_text())
	file.close()
	
	if array == null:
		return
		
	for data in array:
		users_data.push_back(UserData.from_dicc(data))

## Serializa todos los perfiles de `users_data` a JSON y los guarda en `save_path`.
func save_game() -> void:
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	var users = []
	for user in users_data:
		users.push_back(user.to_dicc())
	file.store_string(JSON.stringify(users))
	file.close()

## Busca y retorna la instancia `UserData` correspondiente a `current_user_id`.
## Si no existe coincidencia, retorna un perfil nuevo por defecto.
func get_current_user() -> UserData:
	for user in users_data:
		if user.id == current_user_id:
			return user
	return UserData.new()

## Descuenta el costo en monedas del usuario, agrega el ítem adquirido ("Skin" o "Banner")
## a su inventario y persiste los cambios en disco.
func comprar(tipo_elemento: String, id_elemento:int, valor_elemento: int, user: UserData) -> void:
	user.monedas -= valor_elemento
	if tipo_elemento == "Skin":
		user.skins_id.append(id_elemento)
	elif tipo_elemento == "Banner":
		user.banners_id.append(id_elemento)
	save_game()

## Estructura que almacena el estado individual de avance de un logro para un usuario.
class Desafio:
	var id: int
	var progreso: int
	var completado: bool
	## Reconstruye una instancia `Desafio` desde un diccionario JSON.
	static func from_dicc(dicc: Dictionary) -> Desafio:
		var desafio = Desafio.new()
		desafio.id = dicc.id
		desafio.progreso = dicc.progreso
		desafio.completado = dicc.completado if "completado" in dicc else false
		return desafio
	## Convierte el estado del desafío en un diccionario serializable.
	func to_dicc() -> Dictionary:
		return {
			"id": id,
			"progreso": progreso,
			"completado": completado,
		}

## Estructura que encapsula los registros biométricos y metadatos de una partida jugada.
class SesionData:
	var fecha: int
	var nivel: int
	var grados_brazo: Array
	var rotaciones_brazo: Array
	var rotaciones_grado_izq: Array
	var rotaciones_grado_der: Array
	## Reconstruye una instancia `SesionData` desde un diccionario cargado de un reporte diario.
	static func from_dicc(dicc: Dictionary) -> SesionData:
		var sesion = SesionData.new()
		sesion.fecha = int(dicc.fecha) if "fecha" in dicc else 0
		sesion.nivel = int(dicc.nivel) if "nivel" in dicc else -1
		sesion.grados_brazo.assign(dicc.grados_brazo if "grados_brazo" in dicc else [])
		sesion.rotaciones_brazo.assign(dicc.rotaciones_brazo if "rotaciones_brazo" in dicc else [])
		sesion.rotaciones_grado_izq.assign(dicc.rotaciones_grado_izq if "rotaciones_grado_izq" in dicc else [])
		sesion.rotaciones_grado_der.assign(dicc.rotaciones_grado_der if "rotaciones_grado_der" in dicc else [])
		return sesion
	## Serializa los arreglos de telemetría y metadatos de la partida a diccionario.
	func to_dicc() -> Dictionary:
		return {
			"fecha": fecha,
			"nivel": nivel,
			"grados_brazo": grados_brazo,
			"rotaciones_brazo": rotaciones_brazo,
			"rotaciones_grado_izq": rotaciones_grado_izq,
			"rotaciones_grado_der": rotaciones_grado_der,
		}

## Agrega el registro de una partida al archivo JSON diario del usuario (`data_AAAA-MM-DD.json`),
## creando el directorio correspondiente si aún no existe.
func guardar_datos_usuario(id_usuario: int, datos: Dictionary) -> void:
	var carpeta = "user://users_sessions/%d" % id_usuario
	var ruta = "%s/data_%s.json" % [carpeta, Time.get_date_string_from_system()]
	DirAccess.make_dir_recursive_absolute(carpeta)
	var sesiones: Array = []
	if FileAccess.file_exists(ruta):
		var lectura = FileAccess.open(ruta, FileAccess.READ)
		var previo = JSON.parse_string(lectura.get_as_text())
		lectura.close()
		if previo is Array:
			sesiones = previo
	sesiones.append(datos)
	var file = FileAccess.open(ruta, FileAccess.WRITE)
	file.store_string(JSON.stringify(sesiones))
	file.close()

## Lee un archivo JSON de sesiones diarias desde `ruta` y retorna un arreglo de `SesionData`
## (o `null` si el archivo no existe o está vacío).
func cargar_json(ruta: String) -> Variant:
	var data_sesion: Array[SesionData] = []
	if not FileAccess.file_exists(ruta):
		return null
	var file = FileAccess.open(ruta, FileAccess.READ)
	var resultado = JSON.parse_string(file.get_as_text())
	file.close()
	
	if resultado == null:
		return
		
	for data in resultado:
		data_sesion.push_back(SesionData.from_dicc(data))
	
	return data_sesion

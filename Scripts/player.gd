extends CharacterBody3D

const jump_velocity = 4.5
const dash_distance = 3
const dash_speed = 15.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var saltos = 0
var esquives = 0
var advertencias_brazo: int
var se_advirtio: bool
var advertencias_codo: int
var se_advirtio_codo: bool

@export var ventana_sincronizacion: float = 0.15  # tolerancia en segundos entre ambos giroscopios (important!!)
@export var umbral_giro_individual: float = 1.0

@export var umbral_atasco: float = 0.05
@export var tiempo_maximo_atascado: float = 2.0  # segundos tolerados sin avanzar (importante!!!)

var tiempo_desde_giro_izq: float = 999.0
var tiempo_desde_giro_der: float = 999.0

# Brazo
var intervalo_obtencion_grado: float = 0.5 # Importante!!
var tiempo_transcurrido_para_obtencion: float = 0.0
var grado_obtenido: float
var grados_totales_obtenidos: Array[float] = []

# Codo o antebrazo
var intervalo_obtencion_rotacion: float = 0.5 # Importante!!
var tiempo_transcurrido_para_obtencion_rotacion: float = 0.0
var rotacion_obtenida: float
var rotaciones_totales_obtenidas: Array[float] = []

@onready var grid_map: GridMap = $"../GridMap"

var ultimo_z_limpiado: int = 0

var monedas_recolectadas: int

var cold_down_time: float = 0.5
var cold_down_delta:float = 0
var salto: bool = false

var carril_jugador: int = 1 # 0 izquierda, 1 centro y 2 derecha.

var left_joy_con = 0
var right_joy_con = 1

var posicion_antigua: Vector3
var tiempo_sin_avanzar: float = 0.0

var gravity_left_joy_con: Vector3
var gravity_right_joy_con: Vector3

func _ready() -> void:
	advertencias_brazo = 0
	advertencias_codo = 0
	monedas_recolectadas = 0
	se_advirtio = false
	se_advirtio_codo = false
	posicion_antigua = global_position
	if grid_map:
		ultimo_z_limpiado = grid_map.local_to_map(global_position).z
		
	# In this example we only use the first connected joypad (id 0).
	if 0 not in Input.get_connected_joypads() and 1 not in Input.get_connected_joypads():
		return
		
	if not Input.has_joy_motion_sensors(left_joy_con) and not Input.has_joy_motion_sensors(right_joy_con):
		return

	# We must enable the motion sensors before using them.
	Input.set_joy_motion_sensors_enabled(left_joy_con, true)
	Input.set_joy_motion_sensors_enabled(right_joy_con, true)

	# (Tell the users here that they need to put their joypads on a flat surface and wait for confirmation.)

	# Start the calibration process.
	calibrate_motion()

func _process(delta):
	if not Input.has_joy_motion_sensors(left_joy_con) and not Input.has_joy_motion_sensors(right_joy_con):
		return
	
	if Input.is_joy_motion_sensors_calibrated(left_joy_con) and Input.is_joy_motion_sensors_calibrated(right_joy_con):
		cold_down_delta += delta
		var gyro: Vector3 = Input.get_joy_gyroscope(left_joy_con)
		#var accel: Vector3 = Input.get_joy_accelerometer(left_joy_con)
		var gravity_joy: Vector3 = Input.get_joy_gravity(left_joy_con)
		var grados_left_joy_con = rad_to_deg(atan2(-gravity_joy.y, gravity_joy.x))
		
		var gyro_1: Vector3 = Input.get_joy_gyroscope(right_joy_con)
		#var accel_1: Vector3 = Input.get_joy_accelerometer(right_joy_con)
		var gravity_joy_1: Vector3 = Input.get_joy_gravity(right_joy_con)
		var grados_right_joy_con = rad_to_deg(atan2(-gravity_joy_1.y, -gravity_joy_1.x))
		
		tiempo_desde_giro_izq += delta
		tiempo_desde_giro_der += delta
		if abs(gyro.y) > umbral_giro_individual:
			tiempo_desde_giro_izq = 0.0
		if abs(gyro_1.y) > umbral_giro_individual:
			tiempo_desde_giro_der = 0.0
		
		#var velocidad_y = -gyro.y
		var prom_velocidad_y = -(gyro_1.y + gyro.y)/2
		
		var prom_grado_joy_cons = (grados_left_joy_con + grados_right_joy_con)/2
		#var movimiento_puro: Vector3 = accel - gravity_joy
		#print(int(movimiento_puro.z))
		#var angulo_cambiante = abs(rad_to_deg(atan2(gravity_joy.y, gravity_joy.x)))
		#var angulo_inicial = abs(rad_to_deg(atan2(gravity_inicial.y, gravity_inicial.x)))
		#print(rad_to_deg(atan2(-gravity_joy.y, gravity_joy.x)))
		
		tiempo_transcurrido_para_obtencion += delta
		if tiempo_transcurrido_para_obtencion > intervalo_obtencion_grado:
			grado_obtenido = prom_grado_joy_cons
			grados_totales_obtenidos.append(snapped(grado_obtenido, 0.01))
			tiempo_transcurrido_para_obtencion = 0
		
		if not is_on_floor():
			velocity.y -= gravity * delta
		if prom_grado_joy_cons >= Game.grado_de_flexion and is_on_floor() and not salto:
			if grados_left_joy_con < (Game.grado_de_flexion - 10) or grados_right_joy_con < (Game.grado_de_flexion - 10):
				pass
				#print("No se está flexionando un brazo!!!")
			velocity.y = jump_velocity
			salto = true
			saltos += 1
		elif Game.grado_de_flexion + 10.0 < prom_grado_joy_cons and not se_advirtio:
				advertencias_brazo += 1
				se_advirtio = true
				print("Cantidad de advertencias brazo: ", advertencias_brazo)
				if advertencias_brazo == Game.cantidad_de_advertencias:
					GlobalSignal.warning_brazo.emit() 
					advertencias_brazo = 0
		elif prom_grado_joy_cons < 20 and salto:
			salto = false
			se_advirtio = false
		
		velocity.z = -Game.player_speed
		velocity.x = 0
		move_and_slide()
		if cold_down_delta > cold_down_time:
			var ambos_codos_se_movieron = tiempo_desde_giro_izq < ventana_sincronizacion \
				and tiempo_desde_giro_der < ventana_sincronizacion
			if Game.velocidad_rotacion + 2 < abs(prom_velocidad_y) and not se_advirtio_codo:
				advertencias_codo += 1
				se_advirtio_codo = true
				print("Cantidad de advertencias codo: ", advertencias_codo)
				if advertencias_codo == Game.cantidad_de_advertencias:
					GlobalSignal.warning_codo.emit()
					advertencias_codo = 0
			if abs(prom_velocidad_y) < Game.velocidad_rotacion:
				se_advirtio_codo = false
			if abs(prom_velocidad_y) > Game.velocidad_rotacion:
				if not ambos_codos_se_movieron:
					pass
					#print("Solo se movió un codo, no cuenta el giro")
				else:
					cold_down_delta = 0
					carril_jugador += sign(prom_velocidad_y)
					esquives += 1
					# evita que el mismo gesto se cuente dos veces seguidas
					tiempo_desde_giro_izq = 999.0
					tiempo_desde_giro_der = 999.0
		
		tiempo_transcurrido_para_obtencion_rotacion += delta
		if tiempo_transcurrido_para_obtencion_rotacion > intervalo_obtencion_rotacion:
			rotacion_obtenida = abs(prom_velocidad_y)
			rotaciones_totales_obtenidas.append(snapped(rotacion_obtenida, 0.01))
			tiempo_transcurrido_para_obtencion_rotacion = 0
		
		carril_jugador = clamp(carril_jugador, 0, Game.carriles_juego.size() - 1)
		position.x = move_toward(position.x, Game.carriles_juego[carril_jugador], dash_speed * delta)
		
		var distancia_recorrida = global_position.distance_to(posicion_antigua)
		if distancia_recorrida < umbral_atasco:
			tiempo_sin_avanzar += delta
		else:
			tiempo_sin_avanzar = 0.0
		if tiempo_sin_avanzar >= tiempo_maximo_atascado:
			GlobalSignal.nivel_fallido.emit()
		posicion_antigua = global_position
		
		limpiar_bloques_pasados()

func setear_neutral(device: int) -> void:
	if device == 0:
		gravity_left_joy_con = Input.get_joy_gravity(device).normalized()
	elif device == 1:
		gravity_right_joy_con = Input.get_joy_gravity(device).normalized()

func calibrate_motion():
	Input.start_joy_motion_sensors_calibration(left_joy_con)
	Input.start_joy_motion_sensors_calibration(right_joy_con)
	await get_tree().create_timer(4.0).timeout
	Input.stop_joy_motion_sensors_calibration(left_joy_con)
	Input.stop_joy_motion_sensors_calibration(right_joy_con)

func limpiar_bloques_pasados() -> void:
	if not grid_map:
		return
		
	var celda_actual_z: int = grid_map.local_to_map(global_position).z
	
	if celda_actual_z < ultimo_z_limpiado:
		var fila_a_borrar: int = celda_actual_z + 2
		for carril_x in Game.carriles_juego:
			var celda := Vector3i(carril_x, 0, fila_a_borrar)
			grid_map.set_cell_item(celda, -1)
			
		ultimo_z_limpiado = celda_actual_z

extends CharacterBody3D

@onready var rogue: CharacterModel = $Rogue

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
var esquivando: bool = false

@export var ventana_sincronizacion: float = 0.15  # tolerancia en segundos entre ambos giroscopios (important!!)
@export var umbral_giro_individual: float = 1.0

@export var umbral_atasco: float = 0.05
@export var tiempo_maximo_atascado: float = 2.0  # segundos tolerados sin avanzar (importante!!!)

var tiempo_desde_giro_izq: float = 999.0
var tiempo_desde_giro_der: float = 999.0

# Brazo
var intervalo_obtencion_grado: float = Game.tiempo_obtencion_valores # Importante!!
var tiempo_transcurrido_para_obtencion: float = 0.0
var grado_obtenido: float
var grados_totales_obtenidos: Array[float] = []

# Codo o antebrazo
var intervalo_obtencion_rotacion: float = Game.tiempo_obtencion_valores # Importante!!
var tiempo_transcurrido_para_obtencion_rotacion: float = 0.0
var rotacion_obtenida: float
var rotaciones_totales_obtenidas: Array[float] = []
var rotacion_derecha_obtenida: float
var rotacion_izquierda_obtenida: float
var rotaciones_totales_obtenidas_derecha: Array[float] = []
var rotaciones_totales_obtenidas_izquierda: Array[float] = []

@onready var grid_map: GridMap = $"../GridMap"

var ultimo_z_limpiado: int = 0

var monedas_recolectadas: int

var cold_down_time: float = 0.5
var cold_down_delta:float = 0
var salto: bool = false
var en_salto: bool = false
var gesto_esquivar: bool = false

var carril_jugador: int = 1 # 0 izquierda, 1 centro y 2 derecha.

var left_joy_con = Game.valor_asignado_left_joy_con
var right_joy_con = Game.valor_asignado_right_joy_con

var posicion_antigua: Vector3
var tiempo_sin_avanzar: float = 0.0

var puede_moverse: bool = false

var se_actualizo_posicion: bool = false

var sensores_listos: bool = false
var salto_solicitado: bool = false

var inclinacion_codo_difference_left := 0.0
var inclinacion_codo_difference_right := 0.0

const salto_sound = preload("res://Audio/SoundEffects/Gameplay/jump_short.wav")
const esquivar_sound = preload("res://Audio/SoundEffects/Gameplay/swipe.wav")
const sonido_choque = preload("res://Audio/SoundEffects/Gameplay/kick.wav")

# VARIABLES DE TESTEO ROTACIÓN
var angulo_horizontal_rad_izq: float = 0.0
var angulo_horizontal_rad_der: float = 0.0

## Inicializa el estado del personaje, contadores biométricos y suscripciones a señales globales.
func _ready() -> void:
	rogue.play(&"Idle")
	advertencias_brazo = 0
	advertencias_codo = 0
	monedas_recolectadas = 0
	se_advirtio = false
	se_advirtio_codo = false
	posicion_antigua = global_position
	if grid_map:
		ultimo_z_limpiado = grid_map.local_to_map(global_position).z
	rogue.dodge_finished.connect(func(): esquivando = false)
	GlobalSignal.cuenta_regresiva_terminada.connect(func(): puede_moverse = true)
	GlobalSignal.reiniciar_en_checkpoint.connect(actualizar_posicion)
	GlobalSignal.llego_a_checkpoint.connect(limpiar_bloques_hasta_checkpoint)

## Lee en tiempo real el giroscopio y vector de gravedad de ambos Joy-Con, calcula
## los ángulos de flexo-extensión y velocidad de rotación bilateral, evalúa los umbrales
## terapéuticos para disparar saltos, esquivas o advertencias posturales y registra muestras.
func _process(delta):
	sensores_listos = false
	
	if not puede_moverse:
		return
	
	if not Input.has_joy_motion_sensors(left_joy_con) and not Input.has_joy_motion_sensors(right_joy_con):
		return
	
	if not (Input.is_joy_motion_sensors_calibrated(left_joy_con) and Input.is_joy_motion_sensors_calibrated(right_joy_con)):
		return
	
	sensores_listos = true
	cold_down_delta += delta
	
	# LADO IZQUIERDO
	var gyro: Vector3 = Input.get_joy_gyroscope(left_joy_con)
	var gravity_joy: Vector3 = Input.get_joy_gravity(left_joy_con)
	var grados_left_joy_con = atan2(-gravity_joy.y, gravity_joy.x)
	#var grados_codo_left_joy_con = atan2(-gravity_joy.x, -gravity_joy.z)
	#print(rad_to_deg(angle_difference(GestorControles.angulo_neutro_izquierdo_codo, grados_codo_left_joy_con)))
	
	# LADO DERECHO
	var gyro_1: Vector3 = Input.get_joy_gyroscope(right_joy_con)
	var gravity_joy_1: Vector3 = Input.get_joy_gravity(right_joy_con)
	var grados_right_joy_con = atan2(-gravity_joy_1.y, -gravity_joy_1.x)
	#var grados_codo_right_joy_con = atan2(-gravity_joy_1.x, -gravity_joy_1.z)
	#print(rad_to_deg(angle_difference(GestorControles.angulo_neutro_derecho_codo, grados_codo_right_joy_con)))
	
	# INCLINACIÓN EXTENSIÓN/FLEXIÓN
	var inclinacion_difference_left = rad_to_deg(angle_difference(GestorControles.angulo_neutro_izquierdo, grados_left_joy_con))
	var inclinacion_difference_right = rad_to_deg(angle_difference(GestorControles.angulo_neutro_derecho, grados_right_joy_con))
	
	# ---------------------------------------------------------------------------------------------------------------------------------
	# SECCIÓN DE MEDICIÓN DE ROTACIONES CON GRADOS NO UTILIZADA (DEBE CORREGIRSE)
	# SI SE DESEA VER LOS GRADOS DE ROTACIÓN EN LOS HUD DEJARLOS VISIBLES
	# ROTACIÓN INTERNA/EXTERNA IZQUIERDA
	var giro_horizontal_izq: float = gyro.y
	var movimiento_extension_izq: float = Vector2(gyro.x, gyro.z).length()
	if abs(giro_horizontal_izq) > 0.08 and abs(giro_horizontal_izq) > movimiento_extension_izq * 0.8:
		angulo_horizontal_rad_izq += giro_horizontal_izq * delta
	var grados_izq: float = -rad_to_deg(angle_difference(GestorControles.giroscopio_neutral_izq.y, angulo_horizontal_rad_izq))
	
	# ROTACIÓN INTERNA/EXTERNA DERECHA
	var giro_horizontal_der: float = gyro_1.y
	var movimiento_extension_der: float = Vector2(gyro_1.x, gyro_1.z).length()
	if abs(giro_horizontal_der) > 0.08 and abs(giro_horizontal_der) > movimiento_extension_der * 0.8:
		angulo_horizontal_rad_der += giro_horizontal_der * delta
	var grados_der: float = -rad_to_deg(angle_difference(GestorControles.giroscopio_neutral_der.y, angulo_horizontal_rad_der))
	
	inclinacion_codo_difference_left = grados_izq
	inclinacion_codo_difference_right = grados_der
	
	# ---------------------------------------------------------------------------------------------------------------------------------
	
	tiempo_desde_giro_izq += delta
	tiempo_desde_giro_der += delta
	if abs(gyro.y) > umbral_giro_individual:
		tiempo_desde_giro_izq = 0.0
	if abs(gyro_1.y) > umbral_giro_individual:
		tiempo_desde_giro_der = 0.0
	
	var prom_velocidad_y = -(gyro_1.y + gyro.y)/2 # radianes por segundo
	var prom_grado_joy_cons = (inclinacion_difference_left + inclinacion_difference_right)/2
	#var prom_grado_codo_joy_cons = (inclinacion_codo_difference_left + inclinacion_codo_difference_right)/2
	
	tiempo_transcurrido_para_obtencion += delta
	if tiempo_transcurrido_para_obtencion > intervalo_obtencion_grado:
		grado_obtenido = prom_grado_joy_cons
		grados_totales_obtenidos.append(snapped(grado_obtenido, 0.01))
		tiempo_transcurrido_para_obtencion = 0
	
	# SECCIÓN SALTO
	if prom_grado_joy_cons >= Game.grado_de_flexion and is_on_floor() and not salto:
		if grados_left_joy_con < (Game.grado_de_flexion - 10) or grados_right_joy_con < (Game.grado_de_flexion - 10):
			pass
		salto = true
		salto_solicitado = true
	elif Game.grado_de_flexion + Game.flexibilidad_en_grados < prom_grado_joy_cons and not se_advirtio:
		advertencias_brazo += 1
		se_advirtio = true
		#print("Cantidad de advertencias brazo: ", advertencias_brazo)
		if advertencias_brazo == Game.cantidad_de_advertencias:
			GlobalSignal.warning_brazo.emit()
			advertencias_brazo = 0
	elif prom_grado_joy_cons < Game.grados_zona_reposo and salto:
		salto = false
		se_advirtio = false

	# SECCIÓN ESQUIVAR
	if cold_down_delta > cold_down_time:
		var ambos_codos_se_movieron = tiempo_desde_giro_izq < ventana_sincronizacion \
			and tiempo_desde_giro_der < ventana_sincronizacion
		if Game.velocidad_rotacion + 2 < abs(prom_velocidad_y) and not se_advirtio_codo:
			advertencias_codo += 1
			se_advirtio_codo = true
			#print("Cantidad de advertencias codo: ", advertencias_codo)
			if advertencias_codo == Game.cantidad_de_advertencias:
				GlobalSignal.warning_codo.emit()
				advertencias_codo = 0
		if abs(prom_velocidad_y) < Game.velocidad_rotacion:
			se_advirtio_codo = false
		if abs(prom_velocidad_y) > Game.velocidad_rotacion:
			if ambos_codos_se_movieron:
				cold_down_delta = 0
				#gesto_esquivar = true # forma parte de la medición de los grados de las rotaciones.
				carril_jugador += sign(prom_velocidad_y)
				esquives += 1
				UiSound.reproducir(esquivar_sound)
				if sign(prom_velocidad_y) == 1 and not esquivando:
					esquivando = true
					en_salto = false
					rogue.play(&"Esquivar_der")
				elif sign(prom_velocidad_y) == -1 and not esquivando:
					esquivando = true
					en_salto = false
					rogue.play(&"Esquivar_izq")
				# evita que el mismo gesto se cuente dos veces seguidas
				tiempo_desde_giro_izq = 999.0
				tiempo_desde_giro_der = 999.0
	
	# ----------------------------------------------------------------------------------------------------------------------
	# ESTA SECCIÓN CORRESPONDE A LA VERIFICACIÓN DE QUE EL MOVIMIENTO DE ROTACIÓN INTERNA/EXTERNA VUELVE A LA POSICIÓN INICIAL
	# TAMBIÉN NO SE ESTÁ UTILIZANDO
	#if (
		#abs(inclinacion_codo_difference_left) < Game.grados_zona_reposo_codo
		#and abs(inclinacion_codo_difference_right) < Game.grados_zona_reposo_codo
	#):
		#gesto_esquivar = false
	# ----------------------------------------------------------------------------------------------------------------------
	
	tiempo_transcurrido_para_obtencion_rotacion += delta
	if tiempo_transcurrido_para_obtencion_rotacion > intervalo_obtencion_rotacion:
		rotacion_obtenida = abs(prom_velocidad_y)
		rotacion_izquierda_obtenida = abs(inclinacion_codo_difference_left)
		rotacion_derecha_obtenida = abs(inclinacion_codo_difference_right)
		rotaciones_totales_obtenidas.append(snapped(rotacion_obtenida, 0.01))
		rotaciones_totales_obtenidas_izquierda.append(snapped(rotacion_izquierda_obtenida, 0.01))
		rotaciones_totales_obtenidas_derecha.append(snapped(rotacion_derecha_obtenida, 0.01))
		tiempo_transcurrido_para_obtencion_rotacion = 0

## Aplica gravedad, ejecuta saltos, desplaza al personaje hacia adelante (-Z) y lateralmente
## hacia el carril activo, verifica si quedó atascado y actualiza su estado de animación.
func _physics_process(delta):
	if not puede_moverse or not sensores_listos:
		return
	
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	if salto_solicitado:
		salto_solicitado = false
		if is_on_floor():
			velocity.y = jump_velocity
			en_salto = true
			saltos += 1
			UiSound.reproducir(salto_sound)
	
	velocity.z = -Game.player_speed
	velocity.x = 0
	move_and_slide()
	
	if se_actualizo_posicion:
		if int(position.x) == 0:
			carril_jugador = clamp(1, 0, Game.carriles_juego.size() - 1)
		else:
			carril_jugador = clamp(int(position.x), 0, Game.carriles_juego.size() - 1)
		se_actualizo_posicion = false
	else:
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
	
	update_animaciones()

## Selecciona y reproduce la animación adecuada del modelo 3D según si está esquivando,
## en el aire (salto o caída), detenido o corriendo.
func update_animaciones() -> void:
	if is_on_floor():
		en_salto = false
	if esquivando:
		return
	if not is_on_floor():
		if en_salto:
			rogue.play(&"Jump")
		else:
			rogue.play(&"Aterrizaje")
	elif tiempo_sin_avanzar > 0.0:
		rogue.play(&"Idle")
	else:
		rogue.play(&"Running")

## Elimina del GridMap las celdas de obstáculos que ya quedaron 2 unidades detrás del jugador.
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

## Marca que la posición del personaje fue reubicada (por teletransporte o checkpoint)
## para recalibrar su índice de carril en el siguiente fotograma de física.
func actualizar_posicion() -> void:
	se_actualizo_posicion = true
	salto_solicitado = false
	gesto_esquivar = false # forma parte de la medición de los grados de las rotaciones.

## Despeja los obstáculos del GridMap ubicados hasta 10 celdas delante del checkpoint activo
## para garantizar una reaparición libre de colisiones inmediatas.
func limpiar_bloques_hasta_checkpoint() -> void:
	if not grid_map:
		return
	await get_tree().process_frame
	var z_checkpoint: int = grid_map.local_to_map(Game.posicion_checkpoint).z - 10
	for celda in grid_map.get_used_cells():
		if celda.z > z_checkpoint:
			grid_map.set_cell_item(celda, -1)

## Contabiliza el impacto cuando el jugador choca contra un obstáculo o vehículo,
## emite la alerta al HUD y dispara la derrota si se alcanza el límite de intentos.
func _on_area_choque_body_entered(body: Node3D) -> void:
	if body is GridMap or body is VehicleBody3D or body is StaticBody3D:
		Game.cantidad_de_choques += 1
		UiSound.reproducir(sonido_choque)
		GlobalSignal.hubo_choque.emit()
		if Game.cantidad_de_choques == Game.numero_intentos:
			GlobalSignal.nivel_fallido.emit()

extends CharacterBody3D

const jump_velocity = 4.5
const dash_distance = 3
const dash_speed = 15.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var posicion = 0.5
var saltos = 0

@onready var grid_map: GridMap = $"../GridMap"

var ultimo_z_limpiado: int = 0
var carriles: Array[int] = [-3, 0, 3]

var monedas_recolectadas: int

var cold_down_time: float = 0.5
var cold_down_delta:float = 0
var salto: bool = false

func _ready() -> void:
	monedas_recolectadas = 0
	posicion = position.x
	if grid_map:
		ultimo_z_limpiado = grid_map.local_to_map(global_position).z
	# In this example we only use the first connected joypad (id 0).
	if 0 not in Input.get_connected_joypads():
		return

	if not Input.has_joy_motion_sensors(0):
		return

	# We must enable the motion sensors before using them.
	Input.set_joy_motion_sensors_enabled(0, true)

	# (Tell the users here that they need to put their joypads on a flat surface and wait for confirmation.)

	# Start the calibration process.
	calibrate_motion()

func _process(delta):
	if not Input.has_joy_motion_sensors(0):
		return
	
	if Input.is_joy_motion_sensors_calibrated(0):
		cold_down_delta += delta
		var gyro: Vector3 = Input.get_joy_gyroscope(0)
		var accel: Vector3 = Input.get_joy_accelerometer(0)
		var gravity_joy: Vector3 = Input.get_joy_gravity(0)
		var velocidad_y = -gyro.y
		#var movimiento_puro: Vector3 = accel - gravity_joy
		#print(int(movimiento_puro.z))
		#var angulo_cambiante = abs(rad_to_deg(atan2(gravity_joy.y, gravity_joy.x)))
		#var angulo_inicial = abs(rad_to_deg(atan2(gravity_inicial.y, gravity_inicial.x)))
		#print(rad_to_deg(atan2(-gravity_joy.y, -gravity_joy.x)))
		if not is_on_floor():
			velocity.y -= gravity * delta
		if rad_to_deg(atan2(-gravity_joy.y, -gravity_joy.x)) > Game.grado_de_flexion and is_on_floor() and not salto:
			velocity.y = jump_velocity
			salto = true
			saltos += 1
		elif rad_to_deg(atan2(-gravity_joy.y, -gravity_joy.x)) < 20 and salto:
			salto = false
		
		velocity.z = -Game.player_speed
		velocity.x = 0
		move_and_slide()
		if cold_down_delta > cold_down_time:
			if abs(velocidad_y) > 3:
				cold_down_delta = 0
				posicion += sign(velocidad_y) * dash_distance
		posicion = clamp(posicion, -dash_distance, dash_distance)
		position.x = move_toward(position.x, posicion, dash_speed * delta)
		
		limpiar_bloques_pasados()

func calibrate_motion():
	Input.start_joy_motion_sensors_calibration(0)
	await get_tree().create_timer(3.0).timeout
	Input.stop_joy_motion_sensors_calibration(0)

#func _physics_process(delta):
	#if not is_on_floor():
		#velocity.y -= gravity * delta
	#
	#if Input.is_action_just_pressed("jump") and is_on_floor():
		#velocity.y = jump_velocity
	#
	#velocity.z = -forward_speed
	#velocity.x = 0
	#
	#move_and_slide()
	#
	## var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	## var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#
	#if Input.is_action_just_pressed("move_left"):
		#posicion -= dash_distance
	#elif Input.is_action_just_pressed("move_right"):
		#posicion += dash_distance
	#posicion = clamp(posicion, -dash_distance, dash_distance)
	#position.x = move_toward(position.x, posicion, dash_speed * delta)
	#
	#limpiar_bloques_pasados()

func limpiar_bloques_pasados() -> void:
	if not grid_map:
		return
		
	var celda_actual_z: int = grid_map.local_to_map(global_position).z
	
	if celda_actual_z < ultimo_z_limpiado:
		var fila_a_borrar: int = celda_actual_z + 2
		for carril_x in carriles:
			var celda := Vector3i(carril_x, 0, fila_a_borrar)
			grid_map.set_cell_item(celda, -1)
			
		ultimo_z_limpiado = celda_actual_z

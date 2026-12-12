extends Node

var left_joy_con: int = -1
var right_joy_con: int = -1

var giroscopio_neutral_izq: Vector3
var giroscopio_neutral_der: Vector3
var gravity_left_joy_con := Vector3.DOWN
var gravity_right_joy_con := Vector3.DOWN
var angulo_neutro_izquierdo: float = 0.0
var angulo_neutro_derecho: float = 0.0
var angulo_neutro_izquierdo_codo: float = 0.0
var angulo_neutro_derecho_codo: float = 0.0

## Detecta los mandos ya conectados al iniciar, suscribe eventos de conexión/desconexión
## y mapea los controles de navegación UI si hay al menos dos dispositivos.
func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	for id in Input.get_connected_joypads():
		asignar_mando(id)
	if Input.get_connected_joypads().size() >= 2:
		setup_controles()

## Actualiza las asignaciones de dispositivos cuando un mando se conecta o desconecta en caliente.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		asignar_mando(device)
	else:
		if device == left_joy_con:
			left_joy_con = -1
		if device == right_joy_con:
			right_joy_con = -1
	if Input.get_connected_joypads().size() >= 2:
		setup_controles()

## Identifica si un mando conectado corresponde al Joy-Con izquierdo "(L)" o derecho "(R)"
## según el nombre reportado por el sistema y guarda su ID en el singleton `Game`.
func asignar_mando(device: int) -> void:
	var nombre := Input.get_joy_name(device)
	if "(L)" in nombre:
		left_joy_con = device
		Game.valor_asignado_left_joy_con = device
	elif "(R)" in nombre:
		right_joy_con = device
		Game.valor_asignado_right_joy_con = device
	elif left_joy_con == -1:
		left_joy_con = device
		Game.valor_asignado_left_joy_con = device
	else:
		right_joy_con = device
		Game.valor_asignado_right_joy_con = device

## Vincula un botón físico de un dispositivo específico a una acción del `InputMap` si aún no existe.
func agregar_boton_accion(boton: JoyButton, accion: String, device: int) -> void:
	var evento := InputEventJoypadButton.new()
	evento.device = device
	evento.button_index = boton
	if not InputMap.action_has_event(accion, evento):
		InputMap.action_add_event(accion, evento)

## Vincula un eje analógico de un dispositivo específico a una acción del `InputMap` si aún no existe.
func agregar_stick_accion(stick: JoyAxis, accion: String, device: int, max_value: float) -> void:
	var evento := InputEventJoypadMotion.new()
	evento.device = device
	evento.axis = stick
	evento.axis_value = max_value
	if not InputMap.action_has_event(accion, evento):
		InputMap.action_add_event(accion, evento)

## Configura dinámicamente en el `InputMap` los botones y sticks de ambos Joy-Con en posición
## horizontal para permitir navegar por los menús de la interfaz.
func setup_controles() -> void:
	agregar_boton_accion(JOY_BUTTON_X, "volver", right_joy_con)
	agregar_boton_accion(JOY_BUTTON_B, "asistencia", right_joy_con)
	agregar_boton_accion(JOY_BUTTON_A, "ui_accept", right_joy_con)
	agregar_boton_accion(JOY_BUTTON_X, "ui_up", left_joy_con)
	agregar_boton_accion(JOY_BUTTON_B, "ui_down", left_joy_con)
	agregar_boton_accion(JOY_BUTTON_Y, "ui_right", left_joy_con)
	agregar_boton_accion(JOY_BUTTON_A, "ui_left", left_joy_con)
	agregar_stick_accion(JOY_AXIS_LEFT_X, "ui_up", right_joy_con, 1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_X, "ui_down", right_joy_con, -1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_Y, "ui_right", right_joy_con, 1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_Y, "ui_left", right_joy_con, -1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_X, "ui_up", left_joy_con, -1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_X, "ui_down", left_joy_con, 1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_Y, "ui_right", left_joy_con, -1.0)
	agregar_stick_accion(JOY_AXIS_LEFT_Y, "ui_left", left_joy_con, 1.0)

## Captura el vector de gravedad actual del Joy-Con indicado y calcula mediante `atan2`
## los ángulos neutros de referencia tanto para flexo-extensión como para rotación de codo.
func setear_neutral(device: int) -> void:
	if device == left_joy_con:
		gravity_left_joy_con = Input.get_joy_gravity(device)
		angulo_neutro_izquierdo = atan2(-gravity_left_joy_con.y, gravity_left_joy_con.x)
		angulo_neutro_izquierdo_codo = atan2(-gravity_left_joy_con.x, -gravity_left_joy_con.z)
	elif device == right_joy_con:
		gravity_right_joy_con = Input.get_joy_gravity(device)
		angulo_neutro_derecho = atan2(-gravity_right_joy_con.y, -gravity_right_joy_con.x)
		angulo_neutro_derecho_codo = atan2(-gravity_right_joy_con.x, -gravity_right_joy_con.z)

## Ejecuta la rutina de calibración de sensores IMU de ambos Joy-Con durante 4 segundos,
## registrando los vectores de gravedad neutros a mitad del proceso y el sesgo del giroscopio al finalizar.
func calibrate_motion():
	Input.start_joy_motion_sensors_calibration(left_joy_con)
	Input.start_joy_motion_sensors_calibration(right_joy_con)
	await get_tree().create_timer(2.0).timeout
	setear_neutral(left_joy_con)
	setear_neutral(right_joy_con)
	await get_tree().create_timer(2.0).timeout
	Input.stop_joy_motion_sensors_calibration(left_joy_con)
	Input.stop_joy_motion_sensors_calibration(right_joy_con)
	giroscopio_neutral_der = Input.get_joy_gyroscope(right_joy_con)
	giroscopio_neutral_izq = Input.get_joy_gyroscope(left_joy_con)

## Verifica que ambos controles estén conectados y dispongan de sensores de movimiento;
## de lo contrario, emite la señal de advertencia correspondiente y retorna `false`.
func checkeo_y_calibracion() -> bool:
	if 0 not in Input.get_connected_joypads() or 1 not in Input.get_connected_joypads():
		GlobalSignal.controles_no_conectados.emit()
		return false
	
	if not Input.has_joy_motion_sensors(left_joy_con) or not Input.has_joy_motion_sensors(right_joy_con):
		GlobalSignal.sin_sensor_de_movimiento.emit()
		return false
	
	return true

## Activa la lectura de los sensores IMU en ambos Joy-Con e inicia la calibración de reposo.
func iniciar_calibracion() -> void:
	Input.set_joy_motion_sensors_enabled(left_joy_con, true)
	Input.set_joy_motion_sensors_enabled(right_joy_con, true)
	calibrate_motion()

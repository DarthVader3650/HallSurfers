extends Node

var left_joy_con = 0
var right_joy_con = 1

var gravity_left_joy_con := Vector3.DOWN
var gravity_right_joy_con := Vector3.DOWN
var angulo_neutro_izquierdo: float = 0.0
var angulo_neutro_derecho: float = 0.0

func setear_neutral(device: int) -> void:
	if device == 0:
		gravity_left_joy_con = Input.get_joy_gravity(device)
		angulo_neutro_izquierdo = atan2(-gravity_left_joy_con.y, gravity_left_joy_con.x)
	elif device == 1:
		gravity_right_joy_con = Input.get_joy_gravity(device)
		angulo_neutro_derecho = atan2(-gravity_right_joy_con.y, -gravity_right_joy_con.x)

func calibrate_motion():
	Input.start_joy_motion_sensors_calibration(left_joy_con)
	Input.start_joy_motion_sensors_calibration(right_joy_con)
	await get_tree().create_timer(2.0).timeout
	setear_neutral(left_joy_con)
	setear_neutral(right_joy_con)
	await get_tree().create_timer(2.0).timeout
	Input.stop_joy_motion_sensors_calibration(left_joy_con)
	Input.stop_joy_motion_sensors_calibration(right_joy_con)

func checkeo_y_calibracion() -> bool:
	if 0 not in Input.get_connected_joypads() or 1 not in Input.get_connected_joypads():
		GlobalSignal.controles_no_conectados.emit()
		return false
	
	if not Input.has_joy_motion_sensors(left_joy_con) or not Input.has_joy_motion_sensors(right_joy_con):
		GlobalSignal.sin_sensor_de_movimiento.emit()
		return false
	
	return true
	
func iniciar_calibracion() -> void:
	Input.set_joy_motion_sensors_enabled(left_joy_con, true)
	Input.set_joy_motion_sensors_enabled(right_joy_con, true)
	calibrate_motion()

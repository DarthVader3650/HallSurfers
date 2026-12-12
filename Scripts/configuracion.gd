extends Control

@onready var velocidad: SpinBox = %Velocidad
@onready var cantidad: SpinBox = %Cantidad
@onready var grado: SpinBox = %Grado
@onready var tiempo_total: SpinBox = %TiempoTotal
@onready var choques: SpinBox = %Choques
@onready var volumen_slider: HSlider = $MarginContainer/VBoxContainer/MainContainer/ScrollContainer/VBoxContainer/VolumenContainer/VolumenSlider
@onready var rotacion_speed: SpinBox = %rotacionSpeed
@onready var usuarios_button: Button = %UsuariosButton
@onready var volumen_efectos: HSlider = %VolumenEfectos
@onready var volumen_warnings: HSlider = %VolumenWarnings
@onready var velocidad_slider: HSlider = %VelocidadSlider
@onready var obstaculos_slider: HSlider = %ObstaculosSlider
@onready var grado_flex: SpinBox = %GradoFlex
@onready var grado_reposo_fle_ext: SpinBox = %GradoReposoFleExt
@onready var grado_reposo_rotacion: SpinBox = %GradoReposoRotacion
@onready var warnings: SpinBox = %Warnings

var indice_musica := AudioServer.get_bus_index("Music")
var indice_efectos := AudioServer.get_bus_index("SFX")
var indice_warnings := AudioServer.get_bus_index("Warnings")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Sincroniza todos los controles de la interfaz (sliders y SpinBoxes) con los parámetros
## terapéuticos, de jugabilidad y de volumen almacenados en `Game` y `AudioServer`.
func _ready() -> void:
	warnings.value = Game.cantidad_de_advertencias
	velocidad_slider.value = Game.player_speed
	obstaculos_slider.value = Game.cantidad_obstaculos
	grado_flex.value = Game.flexibilidad_en_grados
	grado_reposo_fle_ext.value = Game.grados_zona_reposo
	grado_reposo_rotacion.value = Game.grados_zona_reposo_codo
	velocidad.value = Game.player_speed
	cantidad.value = Game.cantidad_obstaculos
	grado.value = Game.grado_de_flexion
	tiempo_total.value = Game.tiempo_sesion
	choques.value = Game.numero_intentos
	rotacion_speed.value = Game.velocidad_rotacion
	volumen_slider.grab_focus.call_deferred()
	#volumen_efectos.grab_focus.call_deferred()
	#volumen_warnings.grab_focus.call_deferred()
	volumen_slider.value = db_to_linear(AudioServer.get_bus_volume_db(1))
	volumen_efectos.value = db_to_linear(AudioServer.get_bus_volume_db(2))
	volumen_warnings.value  =db_to_linear(AudioServer.get_bus_volume_db(3))

## Regresa al menú principal al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

## Ajusta el volumen del bus de música convirtiendo el valor lineal del slider a decibelios.
func _on_volumen_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(indice_musica, linear_to_db(value))

## Actualiza la velocidad base de avance del jugador desde el SpinBox.
func _on_velocidad_value_changed(value: int) -> void:
	Game.player_speed = value

## Actualiza la cantidad de obstáculos generados en el nivel desde el SpinBox.
func _on_cantidad_value_changed(value: int) -> void:
	Game.cantidad_obstaculos = value

## Actualiza el ángulo objetivo de flexión requerido para el ejercicio.
func _on_grado_value_changed(value: int) -> void:
	Game.grado_de_flexion = value

## Actualiza la duración total configurada para la sesión terapéutica.
func _on_tiempo_sesion_value_changed(value: float) -> void:
	Game.tiempo_sesion = value

## Actualiza el límite de choques o intentos permitidos antes de finalizar la partida.
func _on_choques_value_changed(value: int) -> void:
	Game.numero_intentos = value

## Actualiza la velocidad de rotación o respuesta angular del personaje.
func _on_rotacion_speed_value_changed(value: int) -> void:
	Game.velocidad_rotacion = value

## Navega hacia la pantalla de selección y gestión de perfiles de usuario.
func _on_usuarios_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/selector_usuarios.tscn")

## Ajusta el volumen del bus de efectos de sonido (SFX) en decibelios.
func _on_volumen_efectos_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(indice_efectos, linear_to_db(value))

## Ajusta el volumen del bus de alertas o advertencias sonoras en decibelios.
func _on_volumen_warnings_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(indice_warnings, linear_to_db(value))

## Navega hacia la pantalla de creación o configuración de contraseña/palabra clave.
func _on_contra_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().change_scene_to_file("res://UI/word_creation.tscn")

## Intercambia las asignaciones de los Joy-Con izquierdo y derecho en `Game`.
func _on_invertir_button_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var valor_left = Game.valor_asignado_left_joy_con
	var valor_right = Game.valor_asignado_right_joy_con
	Game.valor_asignado_right_joy_con = valor_left
	Game.valor_asignado_left_joy_con = valor_right

## Actualiza la velocidad base de avance del jugador desde el control deslizante.
func _on_velocidad_slider_value_changed(value: float) -> void:
	Game.player_speed = value

## Actualiza la cantidad de obstáculos del nivel desde el control deslizante.
func _on_obstaculos_slider_value_changed(value: float) -> void:
	Game.cantidad_obstaculos = value

## Actualiza el margen de tolerancia o flexibilidad angular en grados.
func _on_grado_flex_value_changed(value: float) -> void:
	Game.flexibilidad_en_grados = value

## Actualiza la amplitud en grados de la zona neutra de reposo para flexión/extensión.
func _on_grado_reposo_fle_ext_value_changed(value: float) -> void:
	Game.grados_zona_reposo = value

## Actualiza la amplitud en grados de la zona neutra de reposo para rotación de codo.
func _on_grado_reposo_rotacion_value_changed(value: float) -> void:
	Game.grados_zona_reposo_codo = value

## Actualiza el número máximo de advertencias antes de intervenir o notificar.
func _on_warnings_value_changed(value: float) -> void:
	Game.cantidad_de_advertencias = value

extends Control

@onready var consejo: Label = %Consejo
@onready var contador: Label = %Contador
@onready var timer: Timer = $Timer
@onready var warning_controles: Panel = %WarningControles
@onready var warning_sensores: Panel = %WarningSensores
@onready var cerrar_controles: Button = %CerrarControles
@onready var cerrar_sensores: Button = %CerrarSensores
@onready var ritorno: Button = %Ritorno
@onready var comenzar: Button = %Comenzar

var nivel_escogido = Game.nivel_escogido
var tiempo_en_curso: int = 0

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")
const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const alert_sound = preload("res://Audio/SoundEffects/UI/Retro6.ogg")

## Configura el foco inicial, realiza el fundido de entrada de la interfaz
## y conecta las señales globales de error de hardware (mandos o sensores ausentes).
func _ready() -> void:
	comenzar.grab_focus()
	var tween_2 = self.create_tween()
	tween_2.tween_property(self, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	GlobalSignal.controles_no_conectados.connect(advertencia_controles)
	GlobalSignal.sin_sensor_de_movimiento.connect(advertencia_sensores)

## Actualiza continuamente en pantalla los segundos restantes del temporizador de calibración.
func _process(delta: float) -> void:
	contador.text = str(int(timer.time_left))

## Regresa a la pantalla de selección de modo de jugabilidad.
func _on_ritorno_pressed() -> void:
	UiSound.reproducir(back_sound)
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

## Valida la conexión de los Joy-Con; si es correcta, despliega el mensaje y cuenta regresiva,
## ejecuta la calibración inicial y al finalizar carga la escena del nivel escogido.
func _on_comenzar_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	if not GestorControles.checkeo_y_calibracion():
		return
	
	var posicion_inicial_contador = contador.position
	var posicion_visible_contador = Vector2(posicion_inicial_contador.x, posicion_inicial_contador.y + 50.0)
	
	var tween = create_tween()
	tween.tween_property(consejo, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	
	var tween_2 = create_tween()
	tween_2.set_parallel(true)
	tween_2.tween_property(contador, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween_2.tween_property(contador, "position", posicion_visible_contador, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	timer.start()
	GestorControles.iniciar_calibracion()
	await timer.timeout
	if nivel_escogido == 1:
		get_tree().change_scene_to_file("res://Scenes/nivel_uno.tscn")
	elif nivel_escogido == 2:
		get_tree().change_scene_to_file("res://Scenes/nivel_dos.tscn")
	elif nivel_escogido == 0:
		get_tree().change_scene_to_file("res://Scenes/world.tscn")

## Gestiona la entrada para volver al selector de jugabilidad al presionar "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

## Muestra el panel emergente de advertencia cuando no se detectan controles conectados
## y bloquea los botones principales de la pantalla hasta cerrar el aviso.
func advertencia_controles() -> void:
	warning_controles.visible = true
	UiSound.reproducir(alert_sound)
	cerrar_controles.disabled = false
	cerrar_controles.grab_focus()
	comenzar.disabled = true
	ritorno.disabled = true
	var tween = create_tween()
	tween.tween_property(warning_controles, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

## Muestra el panel emergente de advertencia cuando el mando conectado carece de sensores IMU
## y bloquea los botones principales hasta cerrar el aviso.
func advertencia_sensores() -> void:
	warning_sensores.visible = true
	UiSound.reproducir(alert_sound)
	cerrar_sensores.disabled = false
	cerrar_sensores.grab_focus()
	comenzar.disabled = true
	ritorno.disabled = true
	var tween = create_tween()
	tween.tween_property(warning_sensores, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

## Desvanece el panel de advertencia de controles y rehabilita los botones de navegación.
func _on_cerrar_controles_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var tween = self.create_tween()
	tween.tween_property(warning_controles, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	comenzar.disabled = false
	ritorno.disabled = false
	warning_controles.visible = false

## Desvanece el panel de advertencia de sensores y rehabilita los botones de navegación.
func _on_cerrar_sensores_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	var tween = self.create_tween()
	tween.tween_property(warning_sensores, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	comenzar.disabled = false
	ritorno.disabled = false
	warning_sensores.visible = false

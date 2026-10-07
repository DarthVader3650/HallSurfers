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

func _ready() -> void:
	var tween_2 = self.create_tween()
	tween_2.tween_property(self, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	GlobalSignal.controles_no_conectados.connect(advertencia_controles)
	GlobalSignal.sin_sensor_de_movimiento.connect(advertencia_sensores)
	
func _process(delta: float) -> void:
	contador.text = str(int(timer.time_left))

func _on_ritorno_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

func _on_comenzar_pressed() -> void:
	if not GestorControles.checkeo_y_calibracion():
		return
	
	var posicion_inicial = consejo.position
	var posicion_visible = Vector2(posicion_inicial.x + 100.0, posicion_inicial.y)
	var posicion_inicial_contador = contador.position
	var posicion_visible_contador = Vector2(posicion_inicial_contador.x, posicion_inicial_contador.y + 50.0)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(consejo, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(consejo, "position", posicion_visible, 2.0)\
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

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/selector_jugabilidad.tscn")

func advertencia_controles() -> void:
	cerrar_controles.grab_focus()
	comenzar.disabled = true
	ritorno.disabled = true
	var tween = create_tween()
	tween.tween_property(warning_controles, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

func advertencia_sensores() -> void:
	cerrar_sensores.grab_focus()
	comenzar.disabled = true
	ritorno.disabled = true
	var tween = create_tween()
	tween.tween_property(warning_sensores, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

func _on_cerrar_controles_pressed() -> void:
	var tween = self.create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	get_tree().reload_current_scene()

func _on_cerrar_sensores_pressed() -> void:
	var tween = self.create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	get_tree().reload_current_scene()

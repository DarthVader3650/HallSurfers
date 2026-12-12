extends Control

@onready var ya: Label = $Ya
@onready var timer: Timer = $Timer
@onready var tiempo: Label = $Tiempo

## Inicia el temporizador de preparación previo al arranque del nivel y conecta su finalización.
func _ready() -> void:
	timer.start()
	timer.timeout.connect(_on_timer_timeout)

## Actualiza en pantalla los segundos enteros restantes de la cuenta regresiva.
func _process(delta: float) -> void:
	tiempo.text = str(int(timer.time_left))

## Oculta el contador numérico, emite la señal global `cuenta_regresiva_terminada`
## para habilitar el movimiento del jugador y anima la etiqueta "¡Ya!" antes de ocultarse.
func _on_timer_timeout() -> void:
	tiempo.visible = false
	GlobalSignal.cuenta_regresiva_terminada.emit()
	var tween = create_tween()
	tween.tween_property(ya, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_IN_OUT)\
			.set_trans(Tween.TRANS_CUBIC)
	await tween.finished
	visible = false

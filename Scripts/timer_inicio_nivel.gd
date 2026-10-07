extends Control

@onready var ya: Label = $Ya
@onready var timer: Timer = $Timer
@onready var tiempo: Label = $Tiempo

func _ready() -> void:
	timer.start()
	timer.timeout.connect(_on_timer_timeout)

func _process(delta: float) -> void:
	tiempo.text = str(int(timer.time_left))

func _on_timer_timeout() -> void:
	tiempo.visible = false
	GlobalSignal.cuenta_regresiva_terminada.emit()
	var tween = create_tween()
	tween.tween_property(ya, "modulate:a", 1.0, 1.5)\
			.set_ease(Tween.EASE_IN_OUT)\
			.set_trans(Tween.TRANS_CUBIC)
	await tween.finished
	visible = false

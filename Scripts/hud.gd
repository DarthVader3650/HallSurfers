extends CanvasLayer

@onready var player: CharacterBody3D = $"../Player"
@onready var monedas: Label = %Monedas
@onready var distancia: Label = %Distancia
@onready var puntuación: Label = %Puntuación
@onready var tiempo: Label = %Tiempo
@onready var timer: Timer = $"../Timer"
@onready var warning_2: TextureRect = %Warning_2
@onready var warning: TextureRect = %Warning
@onready var contador_choques: Label = %ContadorChoques
@onready var imagen_contador: TextureRect = %ImagenContador
@onready var left_slider: HSlider = %LeftSlider
@onready var right_slider: HSlider = %RightSlider

var user: Game.UserData = Game.get_current_user()
const warning_sound = preload("res://Audio/SoundEffects/Gameplay/sci_fi_error.wav")

## Conecta las señales globales de advertencias biomecánicas (brazo/codo) y colisiones
## con los métodos de retroalimentación visual del HUD.
func _ready() -> void:
	GlobalSignal.warning_brazo.connect(mostrar_advertencia.bind(warning))
	GlobalSignal.warning_codo.connect(mostrar_advertencia.bind(warning_2))
	GlobalSignal.hubo_choque.connect(efecto_contador)

## Actualiza en cada fotograma de física las monedas, distancia recorrida, puntaje calculado,
## tiempo restante del temporizador y los indicadores angulares de ambos Joy-Con.
func _physics_process(delta: float) -> void:
	monedas.text = "Monedas: " + str(player.monedas_recolectadas)
	distancia.text = "Distancia: " + str(-int(player.position.z)) + " m"
	puntuación.text = "Puntuación: " + str(player.monedas_recolectadas*10 + (-int(player.position.z))*10)
	tiempo.text = "Tiempo restante: " + str(ceil(timer.time_left))
	left_slider.value = player.inclinacion_codo_difference_left
	right_slider.value = player.inclinacion_codo_difference_right

## Reproduce una alerta sonora, activa vibración háptica en ambos Joy-Con y anima
## el ícono de advertencia correspondiente con un pulso de escala durante 5.5 segundos.
func mostrar_advertencia(imagen: TextureRect) -> void:
	UiSound.reproducir(warning_sound, "Warnings")
	Input.start_joy_vibration(0, 0.4, 0.4, 1.0)
	Input.start_joy_vibration(1, 0.4, 0.4, 1.0)
	var tween = create_tween()
	tween.tween_property(imagen, "modulate:a", 1.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.set_loops()
	tween.tween_property(imagen, "scale", Vector2(1.5, 1.5), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(imagen, "scale", Vector2(1.0, 1.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	await get_tree().create_timer(5.5).timeout
	tween.kill()
	var tween_2 = create_tween()
	tween_2.tween_property(imagen, "modulate:a", 0.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

## Actualiza el contador de choques en pantalla y ejecuta un breve parpadeo de opacidad.
func efecto_contador() -> void:
	contador_choques.text = str(Game.cantidad_de_choques)
	var tween = create_tween()
	tween.tween_property(contador_choques, "modulate:a", 0.5, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	await tween.finished
	var tween_2 = create_tween()
	tween_2.tween_property(contador_choques, "modulate:a", 1.0, 0.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)

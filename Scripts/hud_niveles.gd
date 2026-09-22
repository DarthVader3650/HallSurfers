extends CanvasLayer

@onready var puntuacion_partida: Label = %PuntuacionPartida
@onready var monedas_partida: Label = %MonedasPartida
@onready var distancia_partida: Label = %DistanciaPartida
@onready var tiempo_partida: Label = %TiempoPartida
@onready var player: CharacterBody3D = $"../Player"
@onready var warning: TextureRect = %Warning

var game_time: float = 0.0
var game_start: bool = false
var user: Game.UserData = Game.get_current_user()

func _ready() -> void:
	GlobalSignal.warning_brazo.connect(mostrar_advertencia_brazo)
	await get_tree().create_timer(3.9).timeout
	game_start = true

func _physics_process(delta: float) -> void:
	if game_start:
		monedas_partida.text = "Monedas: " + str(player.monedas_recolectadas)
		distancia_partida.text = "Distancia: " + str(-int(player.position.z)) + " m"
		puntuacion_partida.text = "Puntuación: " + str(player.monedas_recolectadas*10 + (-int(player.position.z))*10)
		game_time += delta
		tiempo_partida.text = "Tiempo: " + str(int(game_time)) + " s"

func mostrar_advertencia_brazo() -> void:
	var tween = create_tween()
	tween.tween_property(warning, "modulate:a", 1.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	tween.set_loops()
	tween.tween_property(warning, "scale", Vector2(1.5, 1.5), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(warning, "scale", Vector2(1.0, 1.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	await get_tree().create_timer(7).timeout
	tween.kill()
	var tween_2 = create_tween()
	tween_2.tween_property(warning, "modulate:a", 0.0, 1.0)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_QUINT)
	

extends Button

var data_partida: Game.SesionData

func _ready() -> void:
	pass

func _on_pressed() -> void:
	GlobalSignal.boton_partida_click.emit(data_partida)

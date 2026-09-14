extends Node3D

@onready var boton_compuertas: StaticBody3D = $boton_compuertas

func _ready() -> void:
	boton_compuertas.position.x = Game.carriles_juego.pick_random()

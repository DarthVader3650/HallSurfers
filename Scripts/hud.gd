extends CanvasLayer

@onready var player: CharacterBody3D = $"../Player"
@onready var monedas: Label = %Monedas
@onready var distancia: Label = %Distancia
@onready var puntuación: Label = %Puntuación
@onready var tiempo: Label = %Tiempo
@onready var timer: Timer = $"../Timer"

var user: Game.UserData = Game.get_current_user()

func _physics_process(delta: float) -> void:
	monedas.text = "Monedas: " + str(player.monedas_recolectadas)
	distancia.text = "Distancia: " + str(-int(player.position.z)) + " m"
	puntuación.text = "Puntuación: " + str(player.monedas_recolectadas*10 + (-int(player.position.z))*10)
	tiempo.text = "Tiempo restante: " + str(ceil(timer.time_left))
	

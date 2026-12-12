extends VehicleBody3D

@export var ENGINE_POWER = 0

## Aplica continuamente la fuerza del motor configurada al cuerpo físico del vehículo.
func _physics_process(delta: float) -> void:
	engine_force = ENGINE_POWER

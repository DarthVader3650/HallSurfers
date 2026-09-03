extends VehicleBody3D

@export var ENGINE_POWER = 200

func _physics_process(delta: float) -> void:
	engine_force = ENGINE_POWER

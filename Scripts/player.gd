extends CharacterBody3D

const forward_speed = 10.0
const jump_velocity = 4.5
const dash_distance = 3
const dash_speed = 15.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var posicion = 0.5

@onready var grid_map: GridMap = $"../GridMap"

var ultimo_z_limpiado: int = 0
var carriles: Array[int] = [-3, 0, 3]

var monedas_recolectadas: int

func _ready() -> void:
	monedas_recolectadas = 0
	posicion = position.x
	if grid_map:
		ultimo_z_limpiado = grid_map.local_to_map(global_position).z

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	velocity.z = -forward_speed
	velocity.x = 0
	
	move_and_slide()
	
	# var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if Input.is_action_just_pressed("move_left"):
		posicion -= dash_distance
	elif Input.is_action_just_pressed("move_right"):
		posicion += dash_distance
	posicion = clamp(posicion, -dash_distance, dash_distance)
	position.x = move_toward(position.x, posicion, dash_speed * delta)
	
	limpiar_bloques_pasados()

func limpiar_bloques_pasados() -> void:
	if not grid_map:
		return
		
	var celda_actual_z: int = grid_map.local_to_map(global_position).z
	
	if celda_actual_z < ultimo_z_limpiado:
		var fila_a_borrar: int = celda_actual_z + 2
		for carril_x in carriles:
			var celda := Vector3i(carril_x, 0, fila_a_borrar)
			grid_map.set_cell_item(celda, -1)
			
		ultimo_z_limpiado = celda_actual_z

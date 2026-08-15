extends CharacterBody3D

const forward_speed = 8.0
const jump_velocity = 4.5
const dash_distance = 2.5
const dash_speed = 15.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var posicion = 0

func _ready() -> void:
	posicion = position.x

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	velocity.z = -forward_speed
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if Input.is_action_just_pressed("move_left"):
		posicion -= dash_distance
	elif Input.is_action_just_pressed("move_right"):
		posicion += dash_distance
	posicion = clamp(posicion, -dash_distance, dash_distance)
	position.x = move_toward(position.x, posicion, dash_speed * delta)
	
	move_and_slide()

extends Control

var user: Game.UserData = Game.get_current_user()
@export var meses: Array[ProgressBar]

func _ready() -> void:
	if user.sesiones_mensuales == []:
		user.sesiones_mensuales = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	var mes = 0
	for i in user.sesiones_mensuales:
		meses[mes].value += i
		mes += 1

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/vista_perfil.tscn")

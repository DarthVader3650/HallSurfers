extends CanvasLayer

@onready var resume: Button = %resume
@onready var restart: Button = %restart
@onready var menu: Button = %menu
@onready var quit: Button = %quit
@onready var rango_brazo: Label = %RangoBrazo
@onready var rango_codo: Label = %RangoCodo

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

func _ready() -> void:
	rango_brazo.text += str(Game.grado_de_flexion) + "°"
	rango_codo.text += str(Game.velocidad_rotacion) + " (rad/s)"
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		UiSound.reproducir(back_sound)
		toggle_pause()

func toggle_pause() -> void:
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	if pausar:
		resume.grab_focus()

func _on_resume_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	hide()
	get_tree().paused = false

func _on_restart_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.reintentos_jugador += 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_menu_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

func _on_quit_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().quit()

extends CanvasLayer

@onready var resume: Button = %resume
@onready var restart: Button = %restart
@onready var menu: Button = %menu
@onready var quit: Button = %quit
@onready var rango_brazo: Label = %RangoBrazo
@onready var rango_codo: Label = %RangoCodo

const aceptar_sound = preload("res://Audio/SoundEffects/UI/Modern15.ogg")
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Muestra en las etiquetas del menú de pausa los umbrales terapéuticos configurados
## para flexión de brazo y rotación de codo, y oculta la interfaz al iniciar.
func _ready() -> void:
	rango_brazo.text += str(Game.grado_de_flexion) + "°"
	rango_codo.text += str(Game.velocidad_rotacion) + " (rad/s)"
	hide()

## Detecta la pulsación de la acción "pause" para alternar el estado de pausa de la partida.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		UiSound.reproducir(back_sound)
		toggle_pause()

## Alterna el estado pausado del árbol de escenas y la visibilidad del menú,
## asignando el foco al botón de reanudar cuando se activa la pausa.
func toggle_pause() -> void:
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar
	if pausar:
		resume.grab_focus()

## Oculta el menú de pausa y reanuda la ejecución de la partida.
func _on_resume_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	hide()
	get_tree().paused = false

## Registra un reintento adicional, despausa el juego y reinicia la escena actual.
func _on_restart_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	Game.reintentos_jugador += 1
	get_tree().paused = false
	get_tree().reload_current_scene()

## Despausa el árbol de escenas y regresa al menú principal de usuario.
func _on_menu_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Cierra la aplicación.
func _on_quit_pressed() -> void:
	UiSound.reproducir(aceptar_sound)
	get_tree().quit()

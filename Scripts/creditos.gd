extends Control

@onready var texto: RichTextLabel = %Texto

const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

var scrollbar: VScrollBar
@export var velocidad_scroll = 75.0

func _ready() -> void:
	MenuMusic.reproducir(preload("res://Audio/Music/Sketchbook 2024-10-16.ogg"))
	if texto:
		scrollbar = texto.get_v_scroll_bar()

func _process(delta: float) -> void:
	if scrollbar and scrollbar.value < scrollbar.max_value:
		scrollbar.value += velocidad_scroll * delta

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

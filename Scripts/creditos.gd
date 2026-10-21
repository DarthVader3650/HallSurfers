extends Control

@onready var texto: RichTextLabel = %Texto

var scrollbar: VScrollBar
@export var velocidad_scroll = 75.0

func _ready() -> void:
	MenuMusic.stop()
	if texto:
		scrollbar = texto.get_v_scroll_bar()

func _process(delta: float) -> void:
	if scrollbar and scrollbar.value < scrollbar.max_value:
		scrollbar.value += velocidad_scroll * delta

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

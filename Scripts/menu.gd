extends Control

var user: Game.UserData = Game.get_current_user()

@onready var start: Button = $Panel/VBoxContainer/Start
@onready var marcadores: Button = $Panel/VBoxContainer/Marcadores
@onready var desafíos: Button = $Panel/VBoxContainer/Desafíos
@onready var foto_perfil: TextureRect = %FotoPerfil
@onready var nombre_user: Label = %NombreUser
@onready var monedas_user: Label = %MonedasUser
const ICON = preload("uid://bh1byf0odu58h")

func _ready() -> void:
	foto_perfil.texture = ICON
	nombre_user.text = user.name
	monedas_user.text = str(user.monedas)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

func _on_marcadores_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/marcadores.tscn")

func _on_desafíos_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/desafíos.tscn")

func _on_tienda_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/tienda.tscn")
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

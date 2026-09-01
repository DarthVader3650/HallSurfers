extends Control

@export var tarjetas_tienda: PackedScene
@export var skins_data: Array[SkinData]
@export var banners_data: Array[SkinData]

@onready var skins_container: GridContainer = %SkinsContainer
@onready var cantidad_monedas: Label = %CantidadMonedas
@onready var banners_container: GridContainer = %BannersContainer

var banners_mostrados: bool = false

func _ready() -> void:
	var user: Game.UserData = Game.get_current_user()
	cantidad_monedas.text = str(user.monedas) + " monedas"
	generar_lista_skins()
	user.change_monedas.connect(_on_monedas_change)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")
	
func generar_lista_skins() -> void:
	for datos in skins_data:
		var nueva_tarjeta = tarjetas_tienda.instantiate()
		skins_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elemento_2(datos)

func generar_lista_banners() -> void:
	for datos in banners_data:
		var nueva_tarjeta = tarjetas_tienda.instantiate()
		banners_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elemento_2(datos)

func _on_skins_pressed() -> void:
	banners_container.hide()
	skins_container.visible = true

func _on_banners_pressed() -> void:
	skins_container.hide()
	banners_container.visible = true
	if banners_mostrados == false:
		banners_mostrados = true
		generar_lista_banners()

func _on_monedas_change(value: int) -> void:
	cantidad_monedas.text = str(value) + " monedas"

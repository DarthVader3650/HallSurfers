extends Control

@export var tarjetas_tienda: PackedScene
@export var skins_data: Array[SkinData]
@export var banners_data: Array[SkinData]

@onready var skins_container: GridContainer = %SkinsContainer
@onready var cantidad_monedas: Label = %CantidadMonedas
@onready var banners_container: GridContainer = %BannersContainer
@onready var mensaje_pop_up: Label = %MensajePopUp

var banners_mostrados: bool = false
var pop_up_en_pantalla: bool = false
const back_sound = preload("res://Audio/SoundEffects/UI/Modern14.ogg")

## Muestra el saldo actual de monedas del usuario, genera la grilla inicial de skins
## y suscribe la etiqueta de saldo a los cambios de monedas en tiempo real.
func _ready() -> void:
	var user: Game.UserData = Game.get_current_user()
	cantidad_monedas.text = str(user.monedas) + " monedas"
	generar_lista_skins()
	user.change_monedas.connect(_on_monedas_change)

## Regresa al menú principal de usuario al presionar la acción "volver".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("volver"):
		UiSound.reproducir(back_sound)
		get_tree().change_scene_to_file("res://UI/new_menu.tscn")

## Instancia en la grilla todas las tarjetas correspondientes a `skins_data`.
func generar_lista_skins() -> void:
	for datos in skins_data:
		var nueva_tarjeta = tarjetas_tienda.instantiate()
		skins_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elemento_2(datos)
		nueva_tarjeta.sin_plata.connect(_on_tarjeta_seleccionada)

## Instancia en la grilla todas las tarjetas correspondientes a `banners_data`.
func generar_lista_banners() -> void:
	for datos in banners_data:
		var nueva_tarjeta = tarjetas_tienda.instantiate()
		banners_container.add_child(nueva_tarjeta)
		nueva_tarjeta.setup_elemento_2(datos)

## Alterna la visibilidad hacia la pestaña de avatares (skins).
func _on_skins_pressed() -> void:
	banners_container.hide()
	skins_container.visible = true

## Alterna la visibilidad hacia la pestaña de banners, generándolos bajo demanda en el primer acceso.
func _on_banners_pressed() -> void:
	skins_container.hide()
	banners_container.visible = true
	if banners_mostrados == false:
		banners_mostrados = true
		generar_lista_banners()

## Actualiza el texto de saldo cuando el usuario realiza una compra.
func _on_monedas_change(value: int) -> void:
	cantidad_monedas.text = str(value) + " monedas"

## Despliega una animación ascendente y posterior desvanecimiento de `mensaje_pop_up`
## cuando una compra es rechazada (saldo insuficiente o artículo ya adquirido).
func _on_tarjeta_seleccionada(mensaje: String) -> void:
	mensaje_pop_up.text = mensaje
	var posicion_inicial = mensaje_pop_up.position
	var posicion_visible = Vector2(posicion_inicial.x, posicion_inicial.y - 200)  # sube 200px
	if not pop_up_en_pantalla:
		pop_up_en_pantalla = true
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(mensaje_pop_up, "modulate:a", 1.0, 1.5)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		tween.tween_property(mensaje_pop_up, "position", posicion_visible, 2.0)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		await tween.finished
		
		var tween_2 = create_tween()
		tween_2.set_parallel(true)
		tween_2.tween_property(mensaje_pop_up, "modulate:a", 0.0, 1.5)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		tween_2.tween_property(mensaje_pop_up, "position", posicion_inicial, 2.0)\
				.set_ease(Tween.EASE_OUT)\
				.set_trans(Tween.TRANS_QUINT)
		await tween_2.finished
		pop_up_en_pantalla = false
	

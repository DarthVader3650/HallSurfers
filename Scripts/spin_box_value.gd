extends SpinBox

## Oculta visualmente las flechas laterales nativas del SpinBox mediante texturas transparentes
## y conecta la entrada del LineEdit interno para modificar el valor con izquierda/derecha.
func _ready() -> void:
	add_theme_constant_override("buttons_width", 2)
	get_line_edit().gui_input.connect(_on_line_edit_gui_input)
	add_theme_constant_override("set_min_buttons_width_from_icons", 0)
	add_theme_constant_override("field_and_buttons_separation", 0)
	var blank := _blank_texture()
	for n in ["up", "up_hover", "up_pressed", "up_disabled", "down", "down_hover", "down_pressed", "down_disabled"]:
		add_theme_icon_override(n, blank)

## Genera una textura transparente de 1x1 píxel para reemplazar los íconos por defecto del SpinBox.
func _blank_texture() -> ImageTexture:
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)

## Intercepta las pulsaciones horizontales ("ui_left" / "ui_right") dentro del campo numérico
## para decrementar o incrementar el valor en una unidad de `step` usando los Joy-Con o teclado.
func _on_line_edit_gui_input(event: InputEvent) -> void:
	if not (event.is_action("ui_left") or event.is_action("ui_right")):
		return
	get_line_edit().accept_event()
	if event.is_action_pressed("ui_right"):
		value += step
	elif event.is_action_pressed("ui_left"):
		value -= step

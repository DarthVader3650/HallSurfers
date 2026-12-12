extends Area3D

const coin_sound = preload("res://Audio/SoundEffects/Gameplay/gem_collect.wav")

## Rota continuamente la moneda sobre su eje vertical en cada fotograma de física.
func _physics_process(delta):
	rotation.y += delta

## Detecta la colisión con el jugador, reproduce el efecto de sonido, incrementa
## su contador de monedas recolectadas y elimina la instancia de la escena.
func _on_body_entered(body):
	if body.is_in_group("Player"):
		UiSound.reproducir(coin_sound, "SFX", -8.0)
		body.monedas_recolectadas += 1
		queue_free()

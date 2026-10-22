extends Area3D

const coin_sound = preload("res://Audio/SoundEffects/Gameplay/gem_collect.wav")

func _physics_process(delta):
	rotation.y += delta

func _on_body_entered(body):
	if body.is_in_group("Player"):
		UiSound.reproducir(coin_sound)
		body.monedas_recolectadas += 1
		queue_free()

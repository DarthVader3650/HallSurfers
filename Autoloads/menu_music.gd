extends AudioStreamPlayer

var tween: Tween

func reproducir(nueva_musica: AudioStream, duracion_fade: float = 1.0) -> void:
	if stream == nueva_musica and playing:
		return
	if tween:
		tween.kill()
	if playing:
		tween = create_tween()
		tween.tween_property(self, "volume_db", -40.0, duracion_fade)
		await tween.finished
	stream = nueva_musica
	volume_db = -8.0
	play()

extends AudioStreamPlayer

var tween: Tween

## Reproduce una nueva pista de música aplicando un fundido de salida (fade-out) si ya hay
## otra pista sonando. Si la pista solicitada ya se encuentra activa, ignora la llamada.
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

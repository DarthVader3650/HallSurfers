class_name CharacterModel
extends Node3D

## Emitida cuando finaliza la animación de esquiva lateral hacia la izquierda o derecha.
signal dodge_finished

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree["parameters/StateMachine/playback"]

## Conecta la señal de término de animación del AnimationTree al iniciar el nodo.
func _ready() -> void:
	animation_tree.animation_finished.connect(_on_animation_finished)

## Detecta el fin de las animaciones de esquiva lateral y notifica mediante `dodge_finished`.
func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Player/Dodge_Right" or anim_name == &"Player/Dodge_Left":
		dodge_finished.emit()

## Realiza la transición al estado de animación solicitado solo si no se encuentra activo actualmente.
func play(state: StringName) -> void:
	if playback.get_current_node() != state:
		playback.travel(state)

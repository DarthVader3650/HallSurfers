class_name CharacterModel
extends Node3D

signal dodge_finished

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree["parameters/StateMachine/playback"]

func _ready() -> void:
	animation_tree.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Player/Dodge_Right" or anim_name == &"Player/Dodge_Left":
		dodge_finished.emit()

func play(state: StringName) -> void:
	if playback.get_current_node() != state:
		playback.travel(state)

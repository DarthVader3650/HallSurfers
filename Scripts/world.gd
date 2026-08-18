@tool
extends Node3D

@export_tool_button("Generar Cubos") var hello_action: Callable = hello

@onready var grid_map: GridMap = $GridMap
@onready var player: CharacterBody3D = $Player
@export var suelos: PackedScene

var carriles: Array[int] = [-3, 0, 3]
var spawn_distance = 50

func hello() -> void:
	var used_cells: Array[Vector3i] = grid_map.get_used_cells()
	for cell: Vector3i in used_cells:
		if cell.y == 0:
			grid_map.set_cell_item(cell, -1)

	for i in 10:
		var cell := Vector3i(carriles.pick_random(), 0, randi_range(-6, -70))
		grid_map.set_cell_item(cell, 4)

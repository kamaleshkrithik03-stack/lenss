extends Node2D
@export var principal_line: Line2D
@export var height_of_arrow: float = 70.0
@export var drag_using_the_mouse: bool = true

var dragging: bool = false
func _ready() -> void:
	back_to_axis()

func back_to_axis() -> void:
	pass

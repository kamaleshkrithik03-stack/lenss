extends Node2D
@export var principal_line: Line2D
@export var height_of_arrow: float = 70.0
@export var drag_using_the_mouse: bool = true

var dragging: bool = false
func _ready() -> void:
	back_to_axis()
func _unhandled_input(event: InputEvent) -> void:
	if not drag_using_the_mouse or principal_line == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var mouse_position := get_global_mouse_position()
			var tip_position := get_tip_global()
			var near_base := mouse_position.distance_to(global_position) < 48.0
			var near_tip := mouse_position.distance_to(tip_position) < 48.0
			var near_tail := Geometry2D.get_closest_point_to_segment(mouse_position, global_position, tip_position).distance_to(mouse_position) < 30.0
			if near_base or near_tip or near_tail:
				dragging = true
				get_viewport().set_input_as_handled()
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position()
		back_to_axis()
		get_viewport().set_input_as_handled()
func back_to_axis() -> void:
	if principal_line == null or principal_line.get_point_count() < 2:
		return
	var a: Vector2 = principal_line.to_global(principal_line.get_point_position(0))
	var b: Vector2 = principal_line.to_global(principal_line.get_point_position(1))
	var ab: Vector2 = b - a
	var len_square: float = ab.length_squared()
	if len_square < 0.0001:
		return
	var t: float = clampf((global_position - a).dot(ab) / len_square, 0.0, 1.0)
	global_position = a + ab * t
	
func get_tip_global() -> Vector2:
	return global_position + Vector2(0.0, -height_of_arrow)
	

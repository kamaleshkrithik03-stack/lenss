extends Node2D

@export var arrow_object: Node2D
@export var lens: Node2D
@export var f_left: Label
@export var f_right: Label
@export var lens_half_height: float = 100.0
@export var ray_extend:= 600.0
@export var virtualrays_extend:= 550.0
@export var image_arrow: Node2D
@export var parallel_tolerance:float = 16.0
@export var image_arrow_height: float = 70.0
func _process(_delta: float) -> void:
	queue_redraw()
func _draw() -> void:
	if arrow_object == null or lens == null or f_left == null or f_right == null:
		return
	if not arrow_object.has_method("get_tip_global"):
		return
	var tip: Vector2 = to_local(arrow_object.get_tip_global())
	var o_position: Vector2 = to_local(lens.global_position)
	var focal_poin_left: Vector2 = to_local(f_left.global_position + f_left.size * 0.5)
	var focal_point_right: Vector2 = to_local(f_right.global_position + f_right.size * 0.5)
	focal_poin_left.y = o_position.y
	focal_point_right.y = o_position.y
	var lens_x: float = o_position.x
	var on_left := tip.x <= lens_x
	var far_focus: Vector2 = focal_point_right if on_left else focal_poin_left
	var near_focus: Vector2 = focal_poin_left if on_left else focal_point_right
	var axis_y:= o_position.y
	var near_focal_distance: float = absf(near_focus.x - lens_x)
	var object_distance: float = absf(lens_x - tip.x)
	var object_at_focus: bool = absf(object_distance - near_focal_distance) <= parallel_tolerance
	var is_virtual_zwone: bool = object_distance < near_focal_distance - parallel_tolerance
	var hitlens := Vector2(lens_x, tip.y)
	var direction_r1: Vector2 = (far_focus - hitlens).normalized()
	var direction_r2: Vector2 = (o_position - tip).normalized()

	if object_at_focus:
		var parallel_direction := Vector2(1.0 if on_left else -1.0, 0.0)
		var ray1_end: Vector2 = hitlens + parallel_direction * ray_extend
		var ray2_exit_end: Vector2 = o_position + parallel_direction * ray_extend
		draw_line(tip, hitlens, Color(1, 1, 1), 2.5)
		draw_line(hitlens, ray1_end, Color(1, 1, 1), 2.5)
		draw_line(tip, o_position, Color(1, 1, 1), 2.5)
		draw_line(o_position, ray2_exit_end, Color(1, 1, 1), 2.5)
		if image_arrow != null:
			image_arrow.visible = false
		return

	var ray1_end: Vector2 = hitlens + direction_r1 * maxf(ray_extend, hitlens.distance_to(far_focus) + 250.0)
	draw_line(tip, hitlens, Color(1, 1, 1), 2.5)
	draw_line(hitlens, ray1_end, Color(1, 1, 1), 2.5)
	var ray2_end: Vector2 = tip + direction_r2 * (tip.distance_to(o_position) + ray_extend)
	draw_line(tip, ray2_end, Color(1, 1, 1), 2.5)
	if is_virtual_zwone:
		if direction_r1.length_squared() > 0.0001:
			_dashed_line_draw(hitlens, hitlens - direction_r1 * virtualrays_extend, Color(1, 1, 1, 0.75), 2.0, 10.0, 7.0)
		if direction_r2.length_squared() > 0.0001:
			_dashed_line_draw(o_position, o_position - direction_r2 * virtualrays_extend, Color(1, 1, 1, 0.75), 2.0, 10.0, 7.0)
	var ray1_direction: Vector2 = -direction_r1 if is_virtual_zwone else direction_r1
	var ray2_direction: Vector2 = -direction_r2 if is_virtual_zwone else direction_r2
	if ray1_direction.length_squared() <= 0.001 or ray2_direction.length_squared() < 0.001 or absf(ray1_direction.cross(ray2_direction)) < 0.02:
		image_arrow.visible = false
		return
	var hit_point: Variant = Geometry2D.line_intersects_line(hitlens, ray1_direction, tip, ray2_direction)
	if hit_point == null:
		image_arrow.visible = false
		return
	var image_tip: Vector2 = hit_point
	var height: float = image_tip.y - axis_y
	var valid := is_finite(image_tip.x) and is_finite(image_tip.y) and absf(height) > 1.0 and absf(height) < 2500.0
	image_arrow.visible = valid
	if not valid:
		return
	var scale_y: float = height / -maxf(image_arrow_height, 0.001)
	image_arrow.scale = Vector2(1.0, scale_y)
	image_arrow.global_position = to_global(image_tip) - Vector2(0.0, -image_arrow_height * scale_y)
	image_arrow.modulate = Color(1, 1, 1, 0.75 if is_virtual_zwone else 1)
func _dashed_line_draw(from: Vector2, to: Vector2, color: Color, width: float, dash: float, gap: float) -> void:
	var total: float = from.distance_to(to)
	if total <= 0.001:
		return
	var dir: Vector2 = (to - from) / total
	var dist:= 0.0
	while dist < total:
		var segment_end: float = minf(dist +dash, total)
		draw_line(from + dir * dist, from + dir * segment_end, color, width)
		dist += dash + gap

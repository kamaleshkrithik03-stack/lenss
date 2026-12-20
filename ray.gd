extends Node2D

@export var arrow_object: Node2D
@export var lens: Node2D
@export var f_left: Label
@export var f_right: Label
@export var lens_half_height: float = 100.0
@export var ray_extend:= 500.0
@export var virtualrays_extend:= 550.0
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
	var lens_x: float =  o_position.x
	var top_y: float = o_position.y - lens_half_height
	var lens_top: Vector2 = Vector2(lens_x, top_y)
	
	var direction_r1: Vector2 = (focal_point_right - lens_top).normalized()
	var ray1_end: Vector2 = lens_top + direction_r1 * ray_extend
	draw_line(tip, lens_top, Color(1, 1, 1), 2.5)
	draw_line(lens_top, ray1_end, Color(1, 1, 1), 2.5)
	
	var direction_r2: Vector2 = (o_position - tip).normalized()
	var ray2_end: Vector2 = tip + direction_r2 * (tip.distance_to(o_position) + ray_extend)
	draw_line(tip, ray2_end, Color(1, 1, 1), 2.5)
	var on_left:= tip.x <= lens_x
	var near_focus: Vector2 = focal_poin_left if on_left else focal_point_right
	if absf(lens_x - tip.x) < absf(near_focus.x - lens_x) - 1.0:
		if direction_r1.length_squared() > 0.0001:
			_dashed_line_draw(lens_top, lens_top - direction_r1 * virtualrays_extend, Color(1, 1, 1, 0.75), 2.0, 10.0, 7.0)
	var dx_f: float = focal_poin_left.x - tip.x
	var hit_y: float = tip.y
	if absf(dx_f) > 0.001:
		var t_lens: float = (lens_x - tip.x) / dx_f
		hit_y = tip.y + (focal_poin_left.y - tip.y) * t_lens
	var lens_hit3: Vector2 = Vector2(lens_x, hit_y)
	var exit_direction3L: Vector2 = Vector2(signf(focal_point_right.x - o_position.x), 0.0)
	if exit_direction3L.x == 0.0:
		exit_direction3L.x = 1.0
	draw_line(tip, lens_hit3, Color(1, 1, 1), 2.5)
	draw_line(lens_hit3, lens_hit3 + exit_direction3L * ray_extend, Color(1, 1, 1), 2.5)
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

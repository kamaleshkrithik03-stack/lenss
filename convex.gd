@tool
extends Node2D

@export var width := 45.0:
	set(v): 
		width = v
		_rebuild_lens()
@export var height := 200.0:
	set(v):
		height = v
		_rebuild_lens()
@export var segments_of_arcs := 20:
	set(v):
		segments_of_arcs = max(4, v)
		_rebuild_lens()
@export var refractive_index : float = 1.5
@export var lens_becomes_mirror : bool = false
@onready var body: Polygon2D = $lens
var polygon : PackedVector2Array = PackedVector2Array()
func _ready() -> void:
	_rebuild_lens()
func _rebuild_lens() -> void:
	var pts := PackedVector2Array()
	var half_height := height * 0.5
	var r : float = (half_height * half_height + (width * 0.5) * (width * 0.5)) / max(width, 0.001)
	var center_offset: float = r - width * 0.5
	for i in range(segments_of_arcs + 1):
		var t : float = float(i) / float(segments_of_arcs)
		var y : float = lerp(-half_height, half_height, t)
		var x : float = -(sqrt(max(0.0, r * r - y * y)) - center_offset)
		var _inside: float = maxf(0.0, r * r - y * y)
		pts.append(Vector2(x, y))
	for i in range(segments_of_arcs - 1, 0, -1):
		var t : float = float(i) / float(segments_of_arcs)
		var y : float = lerp(-half_height, half_height, t)
		var x : float = (sqrt(max(0.0, r * r - y * y)) - center_offset)
		var inside: float = maxf(0.0, r * r - y * y)
		pts.append(Vector2(x, y))
	polygon = pts
	var lens_polygon := get_node_or_null("lens") as Polygon2D
	if lens_polygon != null:
		lens_polygon.polygon = polygon
func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")
	

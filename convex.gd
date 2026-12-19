@tool
extends Node2D

@export var width := 45.0:
	set(v): 
		width = v
		_rebuild_lens()
@export var height := 200:
	set(v):
		height = v
		_rebuild_lens()
func _rebuild_lens() -> void:
	pass

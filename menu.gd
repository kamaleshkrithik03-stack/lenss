extends Node2D

@export var convex_button := Button

func _ready() -> void:
	if convex_button != null:
		convex_button.pressed.connect(_on_convex_pressed)
func _on_convex_pressed() -> void:
	get_tree().change_scene_to_file("res://convex.tscn")

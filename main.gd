extends Node2D

@export var menu_button := Button

func _ready() -> void:
	if menu_button != null:
		menu_button.pressed.connect(_on_menu_pressed)
func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")

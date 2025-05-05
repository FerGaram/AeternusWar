extends Control

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		get_tree().change_scene_to_file("res://escenas/menu.tscn")

func _ready():
	# Configurar pantalla completa
	get_window().mode = Window.MODE_FULLSCREEN

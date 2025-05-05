extends Control



func _on_buttonregresar_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_configuracion.tscn")

extends Control


func _on_button_return_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu.tscn")


func _on_button_mapa_1_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/mundo_principal.tscn")


func _on_button_mapa_2_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/mundo_secundario.tscn")

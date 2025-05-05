extends Control


func _on_button_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_mapas.tscn")


func _on_button_multijugador_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_mapas_multi.tscn")


func _on_button_salir_pressed() -> void:
	get_tree().quit()


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_configuracion.tscn")

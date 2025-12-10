extends Control

# Accede al nodo GameState
@onready var game_state: Node = get_node("/root/GameState")

func _on_button_return_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu.tscn")

# Al presionar el botón del mapa 1
func _on_button_mapa_1_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/mundo_principal.tscn"
	get_tree().change_scene_to_file("res://escenas/menu_multijugador.tscn")

# Al presionar el botón del mapa 2
func _on_button_mapa_2_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/mundo_secundario.tscn"
	get_tree().change_scene_to_file("res://escenas/menu_multijugador.tscn")

# Al presionar el botón del mapa 3
func _on_button_mapa_3_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/TercerMundo.tscn"
	get_tree().change_scene_to_file("res://escenas/menu_multijugador.tscn")

extends Node

var menu_abierto: Node = null

# Función para abrir el menú
func abrir_menu():
	var menu_scene = preload("res://escenas/configuracion_gameplay.tscn")
	if menu_abierto == null:
		menu_abierto = menu_scene.instantiate()
		get_tree().root.add_child(menu_abierto)
		menu_abierto.show()
		print("Menú abierto")
		GameState.menu_personaje_abierto=true
	else:
		print("El menú ya está abierto")

# Función para cerrar el menú
func cerrar_menu():
	if menu_abierto != null:
		menu_abierto.queue_free()
		menu_abierto = null
		print("Menú cerrado")
		GameState.menu_personaje_abierto=false
	else:
		print("No hay menú abierto para cerrar")

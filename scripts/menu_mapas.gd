extends Control

@onready var faze: TextureRect = $TextureRect
@onready var game_state: Node = get_node("/root/GameState")

var mapa_instance: Node3D = null
var menu_personaje_instance: Node = null

func _ready() -> void:
	# Se resetea la selección de mapa
	game_state.mapa_seleccionado = ""
#	if game_state.mapa_seleccionado != "":
#		cargar_mapa(game_state.mapa_seleccionado)
#		faze.hide()

func _on_button_mapa_1_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/mundo_principal.tscn"
	cargar_mapa(game_state.mapa_seleccionado)
	faze.hide()

func _on_button_mapa_2_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/mundo_secundario.tscn"
	cargar_mapa(game_state.mapa_seleccionado)
	faze.hide()
	
func _on_button_mapa_3_pressed() -> void:
	game_state.mapa_seleccionado = "res://escenas/TercerMundo.tscn"
	cargar_mapa(game_state.mapa_seleccionado)
	faze.hide()

func cargar_mapa(mapa_path: String) -> void:
	if mapa_instance == null:
		var mapa_scene = load(mapa_path)
		mapa_instance = mapa_scene.instantiate()
		mapa_instance.global_transform.origin = Vector3(0, 0, 0)
		add_child(mapa_instance)

		_on_mapa_cargado()

func _on_mapa_cargado() -> void:
	var player_scene
	GameState.es_juego_local=true
	if game_state.mapa_seleccionado == "res://escenas/mundo_secundario.tscn":
		player_scene = load("res://escenas/Jugador_space.tscn")
	else:
		player_scene = load("res://escenas/JugadorFinal.tscn")

	var player_instance = player_scene.instantiate()
	player_instance.scale = Vector3(0.005, 0.005, 0.005)
	add_child(player_instance)

	if mapa_instance:
		var spawn_marker = mapa_instance.get_node_or_null("SpawnPosition3D")
		if spawn_marker:
			var spawn_position = spawn_marker.global_transform.origin
			player_instance.global_transform.origin = spawn_position + Vector3(0, 2, 0)
		else:
			player_instance.global_transform.origin = Vector3(0, 2, 0)
	else:
		print("mapa_instance no está cargado")

func _on_button_return_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu.tscn")

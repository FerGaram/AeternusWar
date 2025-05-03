extends Control

@onready var hud: CenterContainer = $CenterContainer
@onready var faze: TextureRect = $TextureRect

var peer := ENetMultiplayerPeer.new()
var mapa_instance: Node3D = null

# Obtén el nodo GameState desde la raíz
@onready var game_state: Node = get_node("/root/GameState")

func _ready() -> void:
	# Carga el mapa usando la propiedad "mapa_seleccionado" de GameState
	cargar_mapa(game_state.mapa_seleccionado)

func _on_button_host_pressed() -> void:
	peer.create_server(3000, 6)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	_on_peer_connected(multiplayer.get_unique_id())  # El host también es un peer
	hud.hide()
	faze.hide()

func _on_button_join_pressed() -> void:
	peer.create_client("127.0.0.1", 3000)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	hud.queue_free()  # Elimina completamente el nodo de fondo
	hud.hide()
	faze.hide()

func _on_peer_connected(id: int) -> void:
	var player_scene = load("res://escenas/JugadorFinal.tscn")
	var player_instance = player_scene.instantiate()
	add_child(player_instance)  # Se agrega directamente a la raíz

	player_instance.name = str(id)

	if mapa_instance:
		print("Hijos del mapa:")
		for child in mapa_instance.get_children():
			print("- ", child.name)

		var spawn_marker = mapa_instance.get_node_or_null("SpawnPosition3D")
		if spawn_marker:
			var spawn_position = spawn_marker.global_transform.origin
			print("Posición del spawn:", spawn_position)
			player_instance.global_transform.origin = spawn_position
		else:
			print("SpawnPosition3D no encontrado")
	else:
		print("mapa_instance no está cargado")

func cargar_mapa(mapa: String) -> void:
	if mapa_instance == null:
		var mapa_scene = load(mapa)
		mapa_instance = mapa_scene.instantiate()
		mapa_instance.global_transform.origin = Vector3(0, 0, 0)
		add_child(mapa_instance)

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_mapas.tscn")

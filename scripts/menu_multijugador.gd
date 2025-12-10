extends Control

@onready var hud: CenterContainer = $CenterContainer
@onready var faze: TextureRect = $TextureRect
@onready var game_state: Node = get_node("/root/GameState")
# Referencia al MultiplayerSpawner para las balas
@onready var bullet_spawner: MultiplayerSpawner = $BulletSpawner

var peer := ENetMultiplayerPeer.new()
var mapa_instance: Node3D = null
var spawn_points = []  # Array para almacenar todos los puntos de spawn

# Diccionario para guardar qué personaje tiene cada jugador (CLAVE PARA SINCRONIZACIÓN)
var personajes_jugadores = {}

# Arrays de escenas de jugadores según el mapa
var jugadores_mundo_principal = [
	"res://escenas/Jugador3Final.tscn",
	"res://escenas/Jugador2Final.tscn",
	"res://escenas/JugadorFinal.tscn"
]

var jugadores_space = [
	"res://escenas/Jugador_space.tscn",
]

# Añadir el nodo al grupo para que el jugador pueda encontrarlo
func _enter_tree():
	add_to_group("menu_multijugador")

func _ready() -> void:
	cargar_mapa(game_state.mapa_seleccionado)
	randomize()  # Inicializar generador de números aleatorios
	# Configurar evento de entrada para respawn con la tecla R
	set_process_input(true)

# Manejar la entrada para respawn con la tecla R
func _input(event):
	if event is InputEvent:
		if event.is_action_pressed("ui_redo") or (event is InputEventKey and event.keycode == KEY_K and event.pressed and not event.echo):
			respawn_jugador_local()

func _on_button_host_pressed() -> void:
	peer.create_server(3000, 6)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	# El host también debe crear un jugador para sí mismo
	call_deferred("_crear_jugador_para_id", multiplayer.get_unique_id())
	hud.hide()
	faze.hide()

func _on_button_join_pressed() -> void:
	peer.create_client("127.0.0.1", 3000)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	# No eliminar el HUD antes de ocultarlo
	hud.hide()
	faze.hide()

# Función para obtener el índice de personaje aleatorio según el mapa
func obtener_indice_jugador_aleatorio() -> int:
	var escenas_disponibles = []
	
	if game_state.mapa_seleccionado == "res://escenas/mundo_principal.tscn":
		escenas_disponibles = jugadores_mundo_principal
	else:
		escenas_disponibles = jugadores_space
	
	return randi() % escenas_disponibles.size()

# Función para cargar una escena de jugador por índice
func cargar_escena_jugador_por_indice(indice: int) -> PackedScene:
	var escenas_disponibles = []
	
	if game_state.mapa_seleccionado == "res://escenas/mundo_principal.tscn":
		escenas_disponibles = jugadores_mundo_principal
	else:
		escenas_disponibles = jugadores_space
	
	var ruta_escena = escenas_disponibles[indice]
	print("Cargando escena de jugador: ", ruta_escena)
	return load(ruta_escena)

# Función para crear un jugador para un ID específico
func _crear_jugador_para_id(id: int, indice_personaje: int = -1) -> void:
	# IMPORTANTE: Solo el servidor elige el personaje aleatorio
	if indice_personaje == -1:
		if multiplayer.is_server():
			# El servidor elige el índice aleatorio
			indice_personaje = obtener_indice_jugador_aleatorio()
			personajes_jugadores[id] = indice_personaje
			print("Servidor asignó personaje índice ", indice_personaje, " al jugador ", id)
			# Sincronizar con todos los clientes
			rpc("_sync_personaje_jugador", id, indice_personaje)
		else:
			# Los clientes esperan a recibir el índice del servidor
			print("Cliente esperando índice de personaje del servidor...")
			return
	
	# Si ya tenemos el índice guardado, usarlo
	if personajes_jugadores.has(id):
		indice_personaje = personajes_jugadores[id]
	
	print("Creando jugador ", id, " con personaje índice ", indice_personaje)
	
	var player_scene = cargar_escena_jugador_por_indice(indice_personaje)
	var player_instance = player_scene.instantiate()
	player_instance.name = str(id)
	
	# Escala del personaje
	player_instance.scale = Vector3(0.01, 0.01, 0.01)

	# Establecer quién tiene la autoridad sobre este jugador
	player_instance.set_multiplayer_authority(id)
	
	get_tree().get_root().add_child(player_instance)
	
	# Colocar al jugador en un spawn aleatorio
	if mapa_instance:
		colocar_jugador_en_spawn_aleatorio(player_instance)
	else:
		print("mapa_instance no está cargado")

# RPC para sincronizar qué personaje tiene cada jugador
@rpc("any_peer", "call_local", "reliable")
func _sync_personaje_jugador(id: int, indice: int) -> void:
	personajes_jugadores[id] = indice
	print("Personaje sincronizado para jugador ", id, ": índice ", indice)
	
	# Si el jugador aún no existe, crearlo ahora que tenemos el índice
	if not get_tree().get_root().get_node_or_null(str(id)):
		_crear_jugador_para_id(id, indice)

# Cuando un nuevo jugador se conecta
func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		print("Nuevo jugador conectado: ", id)
		
		# 1. Elegir personaje aleatorio para el nuevo jugador
		var indice_personaje = obtener_indice_jugador_aleatorio()
		personajes_jugadores[id] = indice_personaje
		
		# 2. Sincronizar el personaje con TODOS (incluyendo el nuevo cliente)
		rpc("_sync_personaje_jugador", id, indice_personaje)
		
		# 3. Crear el jugador para el nuevo cliente en el servidor
		call_deferred("_crear_jugador_para_id", id, indice_personaje)
		
		# 4. Sincronizar todos los personajes existentes con el nuevo cliente
		for jugador_id in personajes_jugadores.keys():
			if jugador_id != id:
				rpc_id(id, "_sync_personaje_jugador", jugador_id, personajes_jugadores[jugador_id])
		
		# 5. Notificar al nuevo cliente sobre todos los jugadores existentes
		var jugadores_existentes = [multiplayer.get_unique_id()]
		jugadores_existentes.append_array(multiplayer.get_peers())
		
		for jugador_id in jugadores_existentes:
			if jugador_id != id:
				rpc_id(id, "_sync_crear_jugador", jugador_id)
		
		# 6. Notificar a todos los clientes sobre el nuevo jugador
		rpc("_sync_crear_jugador", id)

# Esta función será llamada remotamente para crear jugadores en todos los clientes
@rpc("any_peer", "call_local", "reliable")
func _sync_crear_jugador(id: int) -> void:
	# No crear el jugador si ya existe
	if get_tree().get_root().get_node_or_null(str(id)):
		print("Jugador ", id, " ya existe, saltando creación")
		return
	
	print("Intentando crear jugador remoto con ID: ", id)
	
	# Verificar si ya tenemos el índice del personaje
	if personajes_jugadores.has(id):
		var indice = personajes_jugadores[id]
		print("Creando jugador remoto ", id, " con personaje índice ", indice)
		_crear_jugador_para_id(id, indice)
	else:
		print("Esperando sincronización de personaje para ID: ", id)

# Función para colocar al jugador en un punto de spawn aleatorio
func colocar_jugador_en_spawn_aleatorio(player: Node3D) -> void:
	# Verificar si ya hemos cargado los spawns
	if spawn_points.is_empty():
		cargar_puntos_spawn()
	
	if not spawn_points.is_empty():
		# Elegir un spawn aleatorio
		var spawn_index = randi() % spawn_points.size()
		var spawn_position = spawn_points[spawn_index].global_transform.origin
		print("Colocando jugador en Spawn " + str(spawn_index + 1) )
		player.global_transform.origin = spawn_position + Vector3(0, 2, 0)
	else:
		# Si no hay spawns, usar una posición por defecto
		print("Error: No hay puntos de spawn disponibles")
		player.global_transform.origin = Vector3(0, 5, 0)

# Función para cargar todos los puntos de spawn
func cargar_puntos_spawn() -> void:
	spawn_points.clear()
	
	# Añadir el punto de spawn original si existe
	var spawn_original = mapa_instance.get_node_or_null("SpawnPosition3D")
	if spawn_original:
		spawn_points.append(spawn_original)
		print("Cargado SpawnPosition3D original")
	
	# Buscar los 3 spawns adicionales
	for i in range(1, 4):  # Buscamos Spawn1, Spawn2 y Spawn3
		var spawn_adicional = mapa_instance.get_node_or_null("Spawn" + str(i))
		if spawn_adicional:
			spawn_points.append(spawn_adicional)
			print("Cargado Spawn" + str(i))
	
	print("Total de spawns cargados: " + str(spawn_points.size()))
	
	# Si no se encontraron spawns, mostrar advertencia
	if spawn_points.is_empty():
		print("¡Advertencia! No se encontraron puntos de spawn en el mapa")

func cargar_mapa(mapa: String) -> void:
	if mapa_instance != null:
		return  # ya estaba cargado

	var mapa_res = load(mapa)
	if not mapa_res:
		printerr("cargar_mapa: no existe la ruta: ", mapa)
		return

	mapa_instance = mapa_res.instantiate()
	mapa_instance.global_transform.origin = Vector3.ZERO
	add_child(mapa_instance)

	var mp_api = get_tree().get_multiplayer()
	#if mp_api.multiplayer_peer != null:
	#	for node in get_tree().get_nodes_in_group("singleplayer_only"):
	#		node.queue_free()

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menu_mapas.tscn")

# Función para respawnear al jugador local en un punto aleatorio
func respawn_jugador_local() -> void:
	var player_id = multiplayer.get_unique_id()
	var player = get_node_or_null("/root/" + str(player_id))
	
	if player:
		colocar_jugador_en_spawn_aleatorio(player)
		print("Jugador respawneado en una ubicación aleatoria")
	else:
		print("No se encontró el jugador local")

# Función para spawnear una bala (llamada desde el jugador)
func spawn_bullet(bullet_scene: PackedScene, spawn_pos: Vector3, direction: Vector3, shooter_id: int, damage: int):
	# Solo el servidor puede spawnear objetos
	if not multiplayer.is_server():
		return
	
	# Instanciar la bala
	var bullet = bullet_scene.instantiate()
	bullet.global_position = spawn_pos
	bullet.set_direction(direction)
	bullet.shooter_id = shooter_id
	bullet.damage = damage
	
	# Añadir como hijo del nodo que tiene el MultiplayerSpawner
	add_child(bullet)
	
	print("🌐 Servidor spawneó bala desde jugador ", shooter_id)

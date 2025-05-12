# res://tests/multijugador_local/test_multijugador_spawn_test.gd
extends "res://addons/gut/test.gd"

var menu_mp

func before_each():
	# 1) Instanciar el script y añadirlo al árbol
	var ScriptMP = load("res://scripts/menu_multijugador.gd")
	menu_mp = ScriptMP.new()
	get_tree().get_root().add_child(menu_mp)
	
	# 2) Mock de GameState como nodo simple
	var fake_gs = Node.new()
	# Añadimos la propiedad manualmente con `set` si no existe
	fake_gs.set("mapa_seleccionado", "res://tests/mocks/dummy_mapa.tscn")
	get_tree().get_root().add_child(fake_gs)
	menu_mp.game_state = fake_gs

	# 3) Inyectar peer de red para no romper referencias de red para no romper referencias
	var peer = ENetMultiplayerPeer.new()
	get_tree().get_multiplayer().multiplayer_peer = peer

	# 4) Preparamos mapa_instance manualmente con tres spawn points
	var fake_map = Node3D.new()
	menu_mp.mapa_instance = fake_map
	# SpawnPosition3D
	var s0 = Marker3D.new()
	s0.name = "SpawnPosition3D"
	s0.global_transform.origin = Vector3(1,0,1)
	fake_map.add_child(s0)
	# Spawn1 y Spawn2
	for i in [1,2]:
		var s = Marker3D.new()
		s.name = "Spawn%d" % i
		s.global_transform.origin = Vector3(i*2,0,i*2)
		fake_map.add_child(s)
	
func test_cargar_puntos_spawn():
	menu_mp.spawn_points.clear()
	menu_mp.cargar_puntos_spawn()
	assert_eq(menu_mp.spawn_points.size(), 3)
	var nombres = []
	for n in menu_mp.spawn_points:
		nombres.append(n.name)
	assert_true("SpawnPosition3D" in nombres)
	assert_true("Spawn1" in nombres)
	assert_true("Spawn2" in nombres)

func test_respawn_jugador_local():
	var id = get_tree().get_multiplayer().get_unique_id()
	var player = Node3D.new()
	player.name = str(id)
	get_tree().get_root().add_child(player)
	player.global_transform.origin = Vector3(10,10,10)

	menu_mp.respawn_jugador_local()
	var new_pos = player.global_transform.origin
	assert_eq(new_pos.y, 2.0)
	var valid = false
	for sp in menu_mp.spawn_points:
		var expected = sp.global_transform.origin + Vector3(0,2,0)
		if new_pos.distance_to(expected) < 0.001:
			valid = true
			break
	assert_true(valid)

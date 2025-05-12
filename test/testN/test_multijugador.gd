# tests/multijugador_local/test_multijugador_setup_test.gd
extends "res://addons/gut/test.gd"
var menu_mp

func before_each():
	var ScriptMP = load("res://scripts/menu_multijugador.gd")
	menu_mp = ScriptMP.new()
	get_tree().get_root().add_child(menu_mp)   # importante

	var fake_gs = load("res://scripts/GameState.gd").new()
	fake_gs.mapa_seleccionado = "res://escenas/mundo_principal.tscn"
	get_tree().get_root().add_child(fake_gs)
	menu_mp.game_state = fake_gs

	var peer = ENetMultiplayerPeer.new()
	get_tree().get_multiplayer().multiplayer_peer = peer


func test_cargar_mapa_instancia_el_nodo():
	# Antes de llamar, no debe haber hijos del mapa
	assert_eq(menu_mp.get_child_count(), 0)
	menu_mp.cargar_mapa("res://escenas/mundo_principal.tscn")
	# Ahora debería añadirse exactamente 1 hijo (el mapa)
	assert_eq(menu_mp.get_child_count(), 1)

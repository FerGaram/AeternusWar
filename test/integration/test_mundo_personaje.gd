# res://test/integration/test_mapa_personaje_integration.gd
extends GutTest

var mundo: Node3D
var jugador: CharacterBody3D
var terreno: Node3D
var camara: Camera3D

func before_each() -> void:
	# Cargar escena principal
	mundo = autoqfree(preload("res://escenas/mundo_principal.tscn").instantiate())
	get_tree().root.add_child(mundo)
	
	# Obtener referencias
	jugador = mundo.get_node("CharacterBody3D2")
	terreno = mundo.get_node("world1")
	camara = jugador.get_node("Camera3D")
	
	# Esperar inicialización física
	await get_tree().physics_frame
	await get_tree().process_frame

# --------------------------------------------------
# Pruebas de Integración Esenciales
# --------------------------------------------------

func test_jugador_colisiona_con_mapa() -> void:
	# Posicionar jugador justo sobre el terreno
	var posicion_segura = terreno.get_node("SpawnPoint").global_position if terreno.has_node("SpawnPoint") else Vector3(-8, 5, 3)
	jugador.global_position = posicion_segura
	
	# Aplicar gravedad
	for i in range(10):
		jugador._physics_process(1.0/60.0)
		await get_tree().physics_frame
	
	assert_true(jugador.is_on_floor(), 
		"El jugador debería estar sobre el terreno después de caer")

func test_jugador_no_cae_a_traves_del_mapa() -> void:
	# Posicionar en el aire
	jugador.global_position = Vector3(0, 10, 0)
	
	# Simular 2 segundos de física (120 frames)
	for i in range(120):
		jugador._physics_process(1.0/60.0)
		await get_tree().physics_frame
	
	assert_true(jugador.is_on_floor(),
		"El jugador debería detenerse sobre el terreno")
	assert_gt(jugador.global_position.y, 0.5,
		"El jugador no debería caer a través del terreno")

func test_camara_sigue_al_jugador() -> void:
	# Mover jugador
	var pos_inicial = camara.global_position
	jugador.global_position += Vector3(5, 0, 5)
	
	# Esperar física y procesamiento
	await get_tree().physics_frame
	await get_tree().process_frame
	
	assert_almost_eq(camara.global_position.x, pos_inicial.x + 5, 0.1,
		"La cámara debería seguir al jugador en eje X")
	assert_almost_eq(camara.global_position.z, pos_inicial.z + 5, 0.1,
		"La cámara debería seguir al jugador en eje Z")

# --------------------------------------------------
# Pruebas de Rendimiento
# --------------------------------------------------

func test_rendimiento_movimiento_suave() -> void:
	var fps_minimo = 30
	var tiempo_prueba = 1.0  # 1 segundo
	var frames = 0
	
	# Medir FPS mientras el jugador se mueve
	var start_time = Time.get_ticks_msec()
	while Time.get_ticks_msec() - start_time < tiempo_prueba * 1000:
		jugador.velocity = Vector3.FORWARD * jugador.velocidad * 0.016
		jugador._physics_process(1.0/60.0)
		await get_tree().physics_frame
		frames += 1
	
	var fps = frames / tiempo_prueba
	assert_gte(fps,float( fps_minimo ),
		"El juego debería mantener al menos %d FPS con movimiento" % fps_minimo)

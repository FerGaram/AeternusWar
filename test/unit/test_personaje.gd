extends GutTest

var character: CharacterBody3D
var floor_body: StaticBody3D

func before_each() -> void:
	# 1) Configuración del suelo a escala adecuada
	floor_body = StaticBody3D.new()
	floor_body.position = Vector3(0, 0, 0)
	
	var floor_collision = CollisionShape3D.new()
	var floor_shape = BoxShape3D.new()
	floor_shape.size = Vector3(100, 1, 100)  # Suelo grande
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	
	add_child_autofree(floor_body)
	
	# 2) Instanciar personaje con escala adecuada
	var char_scene = preload("res://escenas/JugadorFinal.tscn")
	character = char_scene.instantiate()
	
	# Ajustar escala (¡CRUCIAL!)
	character.scale = Vector3(0.1, 0.1, 0.1)
	
	# Posición inicial (1 unidad sobre el suelo)
	character.position = Vector3(0, 1.5, 0)
	
	add_child_autofree(character)
	
	# 3) Esperar suficiente tiempo para física
	for i in range(10):
		await get_tree().physics_frame

func test_personaje_inicialmente_en_el_suelo() -> void:
	# Verificar dimensiones reales
	var collision = character.get_node("CollisionShape3D")
	var shape = collision.shape as CapsuleShape3D
	var scaled_height = (shape.height + 2*shape.radius) * character.scale.y
	
	print("=== Dimensiones Reales ===")
	print("Altura escalada: {scaled_height} unidades")
	print("Posición Y: {character.global_position.y}")
	print("Parte inferior: {character.global_position.y - scaled_height/2}")
	
	# Verificaciones
	assert_almost_eq(character.velocity.y, 0.0, 0.1,
		"El personaje no debería estar cayendo")
	
	assert_true(character.is_on_floor(),
		"El personaje debe estar en el suelo. PosY: %.3f" % character.global_position.y)

func test_personaje_avanza() -> void:
	# 1. Asegurar que está en el suelo
	assert_true(character.is_on_floor(), "El personaje debe estar en el suelo primero")
	
	# 2. Configurar entrada de movimiento SIMULADA
	# Simular que se presiona la tecla "adelante" (Input.is_action_pressed("adelante"))
	var input_action = "adelante"  # Asegúrate que coincide con tu Input Map
	var input_event = InputEventAction.new()
	input_event.action = input_action
	input_event.pressed = true
	Input.parse_input_event(input_event)
	
	# 3. Ejecutar física durante varios frames
	var start_pos = character.global_position
	for i in range(60):  # 1 segundo de simulación (60 frames)
		# Procesar input y física
		character._physics_process(1.0/60.0)
		await get_tree().physics_frame
	
	# 4. Verificar resultados
	var end_pos = character.global_position
	var distance = end_pos.distance_to(start_pos)
	
	print("Resultados del movimiento:")
	print("- Posición inicial: ", start_pos)
	print("- Posición final: ", end_pos)
	print("- Distancia recorrida: ", distance)
	
	# Limpiar input simulado
	input_event.pressed = false
	Input.parse_input_event(input_event)
	
	assert_gt(distance, 5.0, "Debería haberse movido al menos 5 unidades")

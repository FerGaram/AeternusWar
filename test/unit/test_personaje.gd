# res://test/unit/test_personaje.gd
extends GutTest

var character
var floor_body

func before_each() -> void:
	# 1) Configuración del suelo
	floor_body = StaticBody3D.new()
	var mesh = MeshInstance3D.new()
	mesh.mesh = PlaneMesh.new()
	floor_body.add_child(mesh)
	
	var collision = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(10, 0.1, 10)  # Tamaño explícito
	collision.shape = box
	collision.position = Vector3.ZERO  # Usa position en Godot 4
	floor_body.add_child(collision)
	
	get_tree().root.add_child(floor_body)
	
	# 2) Instanciación del personaje
	var char_scene = preload("res://escenas/JugadorFinal.tscn")
	character = char_scene.instantiate()
	get_tree().root.add_child(character)
	
	# 3) Esperas críticas
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().process_frame

func after_each() -> void:
	character.queue_free()
	floor_body.queue_free()

func test_personaje_inicialmente_en_el_suelo() -> void:
	print("Posición Y del personaje: ", character.global_position.y)  # Depuración
	assert_true(character.is_on_floor(), "El personaje debe estar en el suelo")

func test_personaje_avanza() -> void:
	var start_pos = character.global_position
	character.direccion = Vector3(0, 0, 1)
	character.velocity = character.direccion * character.velocidad
	
	character.move_and_slide()
	await get_tree().physics_frame
	
	var end_pos = character.global_position
	print("Movimiento Z: ", end_pos.z - start_pos.z)  # Depuración
	assert_true(end_pos.z > start_pos.z, "Error: No se movió hacia adelante")

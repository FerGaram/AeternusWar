# res://test/unit/test_mundo_principal.gd
extends GutTest

var mundo: Node3D  # Asume que la raíz de la escena es un Node3D
var jugador: CharacterBody3D
var terreno: Node3D  # "world1"

func before_each() -> void:
	# Cargar e instanciar la escena del mundo
	var escena_mundo = preload("res://escenas/mundo_principal.tscn")
	mundo = escena_mundo.instantiate()
	get_tree().root.add_child(mundo)
	
	# Obtener nodos críticos
	jugador = mundo.get_node("CharacterBody3D2") as CharacterBody3D
	terreno = mundo.get_node("world1") as Node3D
	
	# Esperar inicialización
	await get_tree().process_frame
	await get_tree().physics_frame

func after_each() -> void:
	mundo.queue_free()

# ----------------------
# Pruebas principales
# ----------------------

func test_nodos_criticos_existen() -> void:
	# Verificar nodos esenciales
	assert_not_null(mundo.get_node("WorldEnvironment"), "Falta el entorno visual")
	assert_not_null(mundo.get_node("DirectionalLight3D"), "Falta la luz direccional")
	assert_not_null(terreno, "Falta el nodo world1 (terreno)")
	assert_not_null(jugador, "Falta el jugador (CharacterBody3D2)")

func test_jugador_configurado_correctamente() -> void:
	# Verificar colisión y posición inicial del jugador
	var colision = jugador.get_node("CollisionShape3D") as CollisionShape3D
	assert_not_null(colision, "El jugador necesita un CollisionShape3D")
	assert_true(
		jugador.global_position.y >= 0.0,
		"El jugador no debe spawnear bajo el terreno (Y < 0)"
	)

func test_terreno_tiene_colisiones() -> void:
	# Verificar un StaticBody3D en un slider específico (ej. castleSlider)
	var slider = terreno.get_node("castleSlider") as Node3D
	assert_not_null(slider, "No se encontró castleSlider en world1")
	
	var suelo = slider.get_node("StaticBody3D") as StaticBody3D
	assert_not_null(suelo, "castleSlider necesita un StaticBody3D")
	
	var forma_colision = suelo.get_node("CollisionShape3D") as CollisionShape3D
	assert_not_null(forma_colision, "StaticBody3D necesita una forma de colisión")

func test_iluminacion_funciona() -> void:
	# Verificar que la luz direccional afecta al jugador
	var luz = mundo.get_node("DirectionalLight3D") as DirectionalLight3D
	assert_true(luz.visible, "La luz debe estar activa")
	assert_gt(luz.light_energy, 0.0, "La luz debe tener energía > 0")

func test_entorno_visual_cargado() -> void:
	# Verificar configuración del entorno (cielo, niebla, etc.)
	var entorno = mundo.get_node("WorldEnvironment") as WorldEnvironment
	assert_not_null(entorno.environment, "Falta el Environment en WorldEnvironment")

extends Area3D

# Velocidad de la bala
@export var speed: float = 50.0

# Tiempo de vida de la bala (en segundos)
@export var lifetime: float = 5.0

# Daño que causa la bala
var damage: int = 10

# Dirección de movimiento
var direction: Vector3 = Vector3.FORWARD

# ID del jugador que disparó
var shooter_id: int = -1

# Timer para autodestruir la bala
var life_timer: float = 0.0

# Flag para evitar múltiples colisiones
var hit_something: bool = false

func _ready():
	# Conectar señales de colisión
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	
	# Añadir a grupo de balas
	add_to_group("balas")
	
	print("   Bala creada - Shooter ID: ", shooter_id, " Damage: ", damage, " Es local: ", has_meta("is_local_prediction"))

func _physics_process(delta):
	# Mover la bala
	global_position += direction * speed * delta
	
	# Actualizar el timer de vida
	life_timer += delta
	if life_timer >= lifetime:
		print("   Bala expiró por tiempo (ID shooter: ", shooter_id, ")")
		queue_free()

# Establecer la dirección de la bala
func set_direction(new_direction: Vector3):
	direction = new_direction.normalized()
	# Orientar la bala en la dirección de movimiento
	if direction != Vector3.ZERO:
		look_at(global_position + direction, Vector3.UP)

# Cuando la bala colisiona con un cuerpo
func _on_body_entered(body):
	# Evitar múltiples colisiones
	if hit_something:
		return
	
	print("   Bala colisionó con: ", body.name, " (Tipo: ", body.get_class(), ")")
	print("   Shooter ID: ", shooter_id)
	print("   Es bala local: ", has_meta("is_local_prediction"))
	
		# CASO 1: Golpeó a un JUGADOR
	if body.is_in_group("jugador"):
		var hit_player_id = body.name.to_int()
		print("     JUGADOR DETECTADO! Hit Player ID: ", hit_player_id)
		
		# No hacer daño al jugador que disparó
		if hit_player_id == shooter_id:
			print("     Bala del mismo jugador, no hace daño")
			hit_something = true
			queue_free()
			return
		
		# Si es una bala de predicción local, no aplicar daño
		if has_meta("is_local_prediction"):
			print("     Bala de predicción local, ignorando daño")
			hit_something = true
			queue_free()
			return
		
		# Aplicar daño al jugador
		if body.has_method("recibir_dano"):
			print("     Aplicando ", damage, " de daño a jugador ", hit_player_id)
			
			if GameState.es_juego_local or body.is_multiplayer_authority():
				print("     Aplicando daño directo")
				body.recibir_dano(damage)
			else:
				print("     Enviando RPC de daño")
				body.rpc_id(body.get_multiplayer_authority(), "recibir_dano", damage)
		else:
			print("     El jugador no tiene método recibir_dano()")
	
	# CASO 2: Golpeó un TARGET (objetivo de práctica)
	elif body.has_method("bullet_hit"):
		print("     TARGET DETECTADO!")
		
		# No aplicar daño con balas de predicción local (evita daño doble)
		if has_meta("is_local_prediction"):
			print("     Bala de predicción local, ignorando target")
			hit_something = true
			queue_free()
			return
		
		# Llamar a la función bullet_hit del target
		print("     Aplicando ", damage, " de daño al target")
		body.bullet_hit(damage, global_transform)
		print("     Target impactado!")
	
	# CASO 3: Golpeó otra cosa (pared, suelo, etc)
	else:
		print("     Colisión con: ", body.get_class())
	
	# Destruir la bala al colisionar
	hit_something = true
	crear_efecto_impacto()
	queue_free()

# Cuando la bala colisiona con un área
func _on_area_entered(area):
	if hit_something:
		return
	
	print("Bala colisionó con área: ", area.name)
	
	# Destruir la bala
	hit_something = true
	crear_efecto_impacto()
	queue_free()

# Crear efecto visual de impacto (opcional)
func crear_efecto_impacto():
	# Aquí  instanciar partículas de impacto
	pass

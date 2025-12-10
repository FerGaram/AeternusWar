extends Node3D

# Referencia al AnimationPlayer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
# Referencia al flash del disparo
@onready var muzzle_flash: GPUParticles3D = $Sketchfab_Scene/Muzzle
# Referencia al RichTextLabel
@onready var label: RichTextLabel = $Contador_Municion
# Referencia al efecto de sonido de disparo
@onready var disparo_sfx: AudioStreamPlayer3D = $DisparoSFX
# Referencia al efecto de sonido de recarga
@onready var recarga_sfx: AudioStreamPlayer3D = $RecargaSFX

# Punto de spawn de la bala (debes crear un Marker3D como hijo de la pistola)
@onready var bullet_spawn: Marker3D = $BulletSpawn

# Escena de la bala
@export var bullet_scene: PackedScene

# Munición máxima del arma
@export var max_ammo = 12
# Munición actual del arma
var ammo = 12

# Daño por disparo
@export var damage = 10

# Referencia al jugador padre
var player: CharacterBody3D

func _ready() -> void:
	label.add_theme_font_size_override("italics_font_size", 32)
	label.add_theme_font_size_override("normal_font_size", 32)
	label.add_theme_font_size_override("bold_font_size", 32)
	label.add_theme_constant_override("outline_size", 3)
	label.text = "[b]" + str(ammo) + "[/b] /[i]" + str(max_ammo) + "[/i] "
	
	# OBTENER REFERENCIA AL JUGADOR (DEBUG)
	var player_direct = get_parent()
	var player_grandparent = get_parent().get_parent()
	
	if player_grandparent is CharacterBody3D:
		player = player_grandparent
		print("DEBUG PISTOLA: Jugador encontrado en el abuelo. Nombre:", player.name)
	elif player_direct is CharacterBody3D:
		player = player_direct
		print("DEBUG PISTOLA: Jugador encontrado en el padre. Nombre:", player.name)
	else:
		player = null
		print("DEBUG PISTOLA: ERROR - No se encontró el nodo jugador válido.")
	
	# Obtener referencia al jugador
	player = get_parent().get_parent()
	
	# Si no existe el punto de spawn de bala, crearlo
	if not bullet_spawn:
		bullet_spawn = Marker3D.new()
		bullet_spawn.name = "BulletSpawn"
		add_child(bullet_spawn)
		# Posicionar el spawn adelante del arma
		bullet_spawn.position = Vector3(0, 0, -0.5)
	
	# Cargar la escena de bala si no está asignada
	if not bullet_scene:
		bullet_scene = preload("res://escenas/bala.tscn")

# Función para reproducir animación 'idle'
func play_idle():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot" and anim_player.current_animation != "reload":
		anim_player.play("idle")

# Función para reproducir animación 'move'
func play_move():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot" and anim_player.current_animation != "reload":
		anim_player.play("move")

# Función para disparar (VERSIÓN DEFINITIVA Y ROBUSTA)
func shoot():
	# 1. Comprobación de estado
	if ammo <= 0 or anim_player.current_animation == "reload":
		return
		
	# 2. LÓGICA LOCAL DEL DISPARO
	anim_player.stop()
	anim_player.play("shoot")
	muzzle_flash.restart()
	muzzle_flash.emitting = true
	disparo_sfx.play()
	
	# 3. CREACIÓN DE LA BALA (ESTA LLAMADA ES LA QUE QUEREMOS GARANTIZAR)
	disparar_bala() 
	
	# 4. LÓGICA MULTIJUGADOR (AISLADA)
	# Solo ejecutar si hay un entorno de red activo
	if multiplayer.has_multiplayer_peer():
		# Sincronizar el disparo en red
		if player.is_multiplayer_authority():
			# Si tiene autoridad (cliente o servidor), envía el RPC
			player.rpc("sincronizar_disparo", player.global_position, player.get_node("Camera3D").global_rotation)
	
	# 5. ACTUALIZACIÓN FINAL DE ESTADO
	ammo -= 1
	actualizar_contador_municion()

# NUEVA función para disparar la bala
func disparar_bala():
	if not bullet_scene:
		print("  No hay escena de bala asignada")
		return
	
	if not player:
		print("  Player es null")
		return
	
	# 1. Determinar el modo de juego
	var es_single_player = GameState.es_juego_local
	var is_multiplayer_active = multiplayer.has_multiplayer_peer()
	
	print("🎮 Disparando - Single Player: ", es_single_player, " | Multiplayer: ", is_multiplayer_active)
	
	# 2. Control de Autoridad
	# En single player: siempre disparar
	# En multijugador: solo si tienes autoridad
	if not es_single_player:
		if is_multiplayer_active and not player.is_multiplayer_authority():
			print("    No tengo autoridad en multijugador, no disparo")
			return
	
	# 3. Obtener posición y dirección del disparo
	var camera = player.get_node("Camera3D")
	if not camera:
		print("    ERROR: No se encontró Camera3D")
		return
	
	var spawn_pos = bullet_spawn.global_position
	var direction = -camera.global_transform.basis.z
	
	# 4. Shooter ID
	var shooter_id = 0
	if is_multiplayer_active:
		shooter_id = player.name.to_int()
	else:
		shooter_id = player.get_instance_id()  # ID único en single player
	
	print("    Spawn pos: ", spawn_pos)
	print("    Direction: ", direction)
	print("    Shooter ID: ", shooter_id)
	
	# 5. CREAR BALA
	var bullet = bullet_scene.instantiate()
	bullet.global_position = spawn_pos
	bullet.set_direction(direction)
	bullet.shooter_id = shooter_id
	bullet.damage = damage
	
	# En multijugador, marcar como predicción local
	if not es_single_player and is_multiplayer_active:
		bullet.set_meta("is_local_prediction", true)
		print("    Bala marcada como predicción local")
	else:
		print("    Bala REAL (puede causar daño)")
	
	# Añadir la bala a la escena
	get_tree().get_root().add_child(bullet)
	print("    ¡BALA CREADA Y AÑADIDA A LA ESCENA!")
	
	# 6. SINCRONIZACIÓN (SOLO EN MULTIJUGADOR)
	if is_multiplayer_active:
		print("    Sincronizando en red...")
		var menu = buscar_menu_multijugador()
		
		if multiplayer.is_server():
			print("    → Soy servidor, spawneando bala oficial")
			if menu and menu.has_method("spawn_bullet"):
				menu.spawn_bullet(bullet_scene, spawn_pos, direction, shooter_id, damage)
				print("      Bala oficial spawneada")
			else:
				print("      Menu no encontrado")
		else:
			print("    → Soy cliente, enviando RPC al servidor")
			if player and player.has_method("rpc_id"):
				player.rpc_id(1, "solicitar_spawn_bala", spawn_pos, direction, shooter_id, damage)
				print("      RPC enviado")
			else:
				print("      No puedo enviar RPC")
	else:
		print("  🎮 Modo single player, no se necesita sincronización")


func buscar_menu_multijugador():
	# Buscar en el grupo
	var nodes = get_tree().get_nodes_in_group("menu_multijugador")
	if nodes.size() > 0:
		print("     Menu encontrado en grupo: ", nodes[0].name)
		return nodes[0]
	
	# Buscar por nombre común
	var menu = get_node_or_null("/root/Control")
	if menu:
		print("     Menu encontrado en /root/Control")
		return menu
	
	# Buscar en la raíz
	for child in get_tree().get_root().get_children():
		if child.has_method("spawn_bullet"):
			print("     Menu encontrado en raíz: ", child.name)
			return child
	
	print("     No se encontró menú multijugador")
	return null
	
# Función para actualizar el contador de munición
func actualizar_contador_municion():
	if ammo > max_ammo/2:
		label.text = "[b]" + str(ammo) + "[/b] /[i]" + str(max_ammo) + "[/i] "
	elif ammo > max_ammo/4:
		label.text = "[color=yellow][b]" + str(ammo) + "[/b][/color] /[i]" + str(max_ammo) + "[/i] "
	else:
		label.text = "[color=red][b]" + str(ammo) + "[/b][/color] /[i]" + str(max_ammo) + "[/i] "

# Función para reproducir animación de disparo (sincronización remota)
func reproducir_animacion_disparo():
	if anim_player.current_animation != "reload":
		anim_player.stop()
		anim_player.play("shoot")
		muzzle_flash.restart()
		muzzle_flash.emitting = true
		disparo_sfx.play()

# Función para recargar
func reload():
	if ammo < max_ammo and anim_player.current_animation != "reload":
		# Reproduce la animación, y no hace nada hasta que termine
		anim_player.stop()
		anim_player.play("reload")
		# Reproduce el efecto de sonido de recarga
		recarga_sfx.play()
		label.text = "[color=blue][b]" + str(ammo) + "[/b][/color] /[i]" + str(max_ammo) + "[/i] "
		
		# Sincronizar recarga en red
		if player.is_multiplayer_authority() or (player.has_method("is_multiplayer_authority") and player.is_multiplayer_authority()):
			player.rpc("sincronizar_recarga")

# Función para reproducir animación de recarga (sincronización remota)
func reproducir_animacion_recarga():
	if anim_player.current_animation != "reload":
		anim_player.stop()
		anim_player.play("reload")
		recarga_sfx.play()

# Cuando haya terminado una animación
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	# Si la animación finalizada es 'reload'
	if anim_name == "reload":
		ammo = max_ammo
		actualizar_contador_municion()
	# Si la animación terminada es 'shoot' y no queda munición
	if anim_name == "shoot" and ammo <= 0:
		reload()

# RPC para solicitar al servidor que spawnee una bala
@rpc("any_peer", "reliable")
func solicitar_spawn_bala(spawn_pos: Vector3, direction: Vector3, shooter_id: int, damage: int):
	# Solo el servidor procesa esto
	if not multiplayer.is_server():
		return
	
	print("  Servidor recibió solicitud de bala de jugador ", shooter_id)
	
	# Buscar el menú multijugador
	var menu = buscar_menu_multijugador()
	if menu and menu.has_method("spawn_bullet"):
		# Cargar la escena de bala
		var bullet_scene = load("res://escenas/bala.tscn")
		menu.spawn_bullet(bullet_scene, spawn_pos, direction, shooter_id, damage)

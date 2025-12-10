extends CharacterBody3D

var velocidad: int = 900
var direccion: Vector3

# Física
const GRAVEDAD: float = 98.00
const FUERZA_SALTO: float = 35.0

# Vida
var vida_maxima: int = 100
var vida_actual: int = 100

signal personaje_muerto

# Cámara
@export var sensibilidad: float = 0.001
@onready var camara: Camera3D = $Camera3D

# Animación (BlendSpace2D)
@onready var animation_tree: AnimationTree = $AnimationTree

# Manejo de la pistola
@onready var pistol = $Camera3D/Pistol

# HealthBar
@onready var health_bar: ProgressBar = $HealthBar

# Punto de mira
@onready var mira: TextureRect = $Mira

# Efecto de sonido de daño
@onready var damage_sfx: AudioStreamPlayer3D = $DamageSFX

# --- VARIABLES PARA RESPAWN ---
var posicion_respawn: Vector3 = Vector3.ZERO

# Control de si el jugador puede abrir el menú
var puede_abrir_menu: bool = true
var camara_activa: bool = true
var escena_actual : String = ""
var contador : int = 0

# Variables para sincronización en red
var ultima_posicion := Vector3.ZERO
var ultima_rotacion := Vector3.ZERO
var ultimo_input_dir := Vector2.ZERO
var ultimo_estado_suelo := true

func _enter_tree():
	set_multiplayer_authority(str(name).to_int())

func _ready():
	# IMPORTANTE: Activar el AnimationTree ANTES de verificar la autoridad
	animation_tree.active = true
	
	if is_multiplayer_authority() or GameState.es_juego_local:
		# Esto es el jugador local
		mira.visible = true
		camara.current = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		health_bar.visible = true
		
	else:
		# Este es un jugador remoto
		camara.current = false
		mira.visible = false
		health_bar.visible = false
		
	add_to_group("jugador")
	actualizar_barra_vida()
	posicion_respawn = global_position
	
	var menu = buscar_menu_multijugador()
	if menu:
		print("Menú multijugador encontrado y conectado al jugador")
	
	if GameState.menu_personaje_abierto == true and (is_multiplayer_authority() or GameState.es_juego_local):
		cerrar_menu()

func _physics_process(delta):
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
	
	caminar(delta)
	move_and_slide()
	aplicar_gravedad(delta)
	saltar(delta)
	
	# Sincronizar posición y rotación
	if global_position.distance_to(ultima_posicion) > 0.1 or rotation != ultima_rotacion:
		rpc("actualizar_posicion", global_position, rotation)
		ultima_posicion = global_position
		ultima_rotacion = rotation

@rpc("unreliable_ordered")
func actualizar_posicion(pos: Vector3, rot: Vector3) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		global_position = pos
		rotation = rot

func respawn():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	var menu = buscar_menu_multijugador()
	
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		menu.colocar_jugador_en_spawn_aleatorio(self)
		print("¡Respawn en posición aleatoria!")
	else:
		global_position = posicion_respawn + Vector3(0, 5, 0)
		print("¡Respawn en posición inicial! (No se encontró el menú multijugador)")
	
	velocity = Vector3.ZERO
	vida_actual = vida_maxima
	actualizar_barra_vida()
	
	rpc("sincronizar_respawn", global_position, vida_actual)

@rpc("any_peer", "reliable")
func sincronizar_respawn(pos: Vector3, nueva_vida: int) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		global_position = pos
		vida_actual = nueva_vida
		actualizar_barra_vida()

func buscar_menu_multijugador():
	var menu = get_parent()
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		return menu
	
	menu = get_node("/root").find_child("*menu_multijugador*", false, false)
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		return menu
	
	var nodes = get_tree().get_nodes_in_group("menu_multijugador")
	if nodes.size() > 0:
		return nodes[0]
	
	return null

func _input(event):
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	mover_camara(event)
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
		recibir_dano(10)
	
	if Input.is_action_just_pressed("disparar"):
		pistol.shoot()
	if Input.is_action_just_pressed("recargar"):
		pistol.reload()
	if Input.is_action_just_pressed("apuntar"):
		camara.fov = 55
		pistol.position.x = 0
		mira.visible = true
	if Input.is_action_just_released("apuntar"):
		camara.fov = 75
		pistol.position.x = 0.15
		mira.visible = false
	
	if event is InputEventKey and event.keycode == KEY_K and event.pressed:
		respawn()
	
	if event is InputEventKey and event.keycode == KEY_TAB and event.pressed:
		if contador == 0:
			abrir_menu()
			contador += 1
		else:
			cerrar_menu()
			contador = 0
			
	# Salir al menú con ESC
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		volver_al_menu()
		return

# Función: Volver al menú principal
func volver_al_menu():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
	
	# Restaurar el cursor del mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Si estás en multijugador, desconectar
	if multiplayer.has_multiplayer_peer():
		multiplayer.multiplayer_peer = null
	
	# Cambiar a la escena del menú (ajusta la ruta según tu proyecto)
	get_tree().change_scene_to_file("res://escenas/menu.tscn")

func abrir_menu():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	puede_abrir_menu = false
	camara_activa = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	MenuManager.abrir_menu()

func cerrar_menu():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	camara_activa = true
	puede_abrir_menu = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	MenuManager.cerrar_menu()

func _process(delta):
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
	
	ocultar_raton()

func caminar(delta):
	var input_dir = Vector2(
		Input.get_axis("izquierda", "derecha"),
		Input.get_axis("adelante", "atras")
	)
	
	direccion = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	velocity.x = direccion.x * velocidad * delta
	velocity.z = direccion.z * velocidad * delta
	
	if input_dir != Vector2.ZERO and is_on_floor():
		pistol.play_move()
	else:
		pistol.play_idle()
	
	# Actualizar animación localmente
	animation_tree.set("parameters/Strafe/blend_position", input_dir)
	
	# Solo sincronizar cuando hay cambios significativos
	if input_dir.distance_to(ultimo_input_dir) > 0.1 or is_on_floor() != ultimo_estado_suelo:
		rpc("sincronizar_animacion", input_dir, is_on_floor())
		ultimo_input_dir = input_dir
		ultimo_estado_suelo = is_on_floor()

@rpc("unreliable_ordered")
func sincronizar_animacion(input_dir: Vector2, en_suelo: bool) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		# Verificar que el AnimationTree existe y está activo
		if animation_tree and animation_tree.active:
			animation_tree.set("parameters/Strafe/blend_position", input_dir)
			
			# Sincronizar animaciones de la pistola si existe
			if pistol and pistol.has_method("play_move") and pistol.has_method("play_idle"):
				if input_dir != Vector2.ZERO and en_suelo:
					pistol.play_move()
				else:
					pistol.play_idle()
	
func aplicar_gravedad(delta):
	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta
	else:
		velocity.y = 0
		# Solo cambiar a Strafe si no estamos en otra animación importante
		if animation_tree.get("parameters/Transition/current_state") != "Jumping":
			animation_tree.set("parameters/Transition/transition_request", "Strafe")

func saltar(delta):
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = FUERZA_SALTO
		animation_tree.set("parameters/Transition/transition_request", "Jumping")
		
		rpc("sincronizar_salto")

@rpc("any_peer", "call_local", "reliable")
func sincronizar_salto() -> void:
	if animation_tree and animation_tree.active:
		animation_tree.set("parameters/Transition/transition_request", "Jumping")

func mover_camara(event):
	if not camara_activa:
		return
		
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * sensibilidad)
		camara.rotate_x(-event.relative.y * sensibilidad)
		camara.rotation.x = clamp(camara.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func ocultar_raton():
	if Input.is_action_just_pressed("ocultar_mouse"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			
func recibir_dano(cantidad: int):
	print("  recibir_dano() llamada - Jugador: ", name, " Cantidad: ", cantidad)
	print("   Vida antes: ", vida_actual)
	print("   Tiene autoridad: ", is_multiplayer_authority())
	print("   Es juego local: ", GameState.es_juego_local)
	
	# En single player o si tenemos autoridad, aplicar el daño
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		print("     No tiene autoridad y no es juego local, ignorando")
		return
	
	vida_actual -= cantidad
	vida_actual = max(vida_actual, 0)
	actualizar_barra_vida()
	
	print("   Vida después: ", vida_actual)
	print("     Daño aplicado")
	
	# Solo sincronizar en multijugador
	if not GameState.es_juego_local:
		rpc("sincronizar_dano", vida_actual)
	
	if vida_actual <= 0:
		print("     Vida = 0, muriendo")
		morir()

@rpc("any_peer", "reliable")
func sincronizar_dano(nueva_vida: int) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		vida_actual = nueva_vida
		actualizar_barra_vida()
		
		if vida_actual <= 0:
			mostrar_efectos_muerte()

func actualizar_barra_vida():
	if health_bar:
		health_bar.value = vida_actual
		health_bar.max_value = vida_maxima

func mostrar_efectos_muerte():
	print("Jugador remoto muerto (efectos visuales)")

func morir():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	emit_signal("personaje_muerto")
	print("¡Has muerto!")
	
	respawn()
	
	rpc("sincronizar_muerte")

@rpc("any_peer", "reliable")
func sincronizar_muerte() -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		mostrar_efectos_muerte()

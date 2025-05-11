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
@onready var animation_tree: AnimationTree = $AnimationTree  # Ajusta la ruta según tu escena

# Manejo de la pistola
@onready var pistol = $Camera3D/Pistol

# HealthBar
@onready var health_bar: ProgressBar = $HealthBar

# Punto de mira
@onready var mira: TextureRect = $Mira

# --- VARIABLES PARA RESPAWN ---
var posicion_respawn: Vector3 = Vector3.ZERO  # Posición de respawn por defecto

# Control de si el jugador puede abrir el menú
var puede_abrir_menu: bool = true
var camara_activa: bool = true
var escena_actual : String = ""
var contador : int = 0

func _ready():
	# Hacer la mira invisible
	mira.visible = false
	
	# Añadir el nodo al grupo "jugador" para facilitar la detección
	add_to_group("jugador")
	animation_tree.active = true
	actualizar_barra_vida()
	posicion_respawn = global_position  # Guarda la posición inicial al cargar
	
	# Intentar encontrar el menú multijugador
	var menu = buscar_menu_multijugador()
	if menu:
		print("Menú multijugador encontrado y conectado al jugador")
	
	print("El menu esta:", GameState.menu_personaje_abierto)

	# Si el menú está abierto, cerrarlo antes de cargar el jugador
	if GameState.menu_personaje_abierto == true:
		cerrar_menu()

func respawn():
	# Intentar obtener un spawn aleatorio del menú multijugador
	var menu = buscar_menu_multijugador()
	
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		# Si encontramos el menú, usar su sistema de spawns aleatorios
		menu.colocar_jugador_en_spawn_aleatorio(self)
		print("¡Respawn en posición aleatoria!")
	else:
		# Fallback a la posición original si no encontramos el menú
		global_position = posicion_respawn + Vector3(0, 5, 0)
		print("¡Respawn en posición inicial! (No se encontró el menú multijugador)")
	
	# Resetear estado del jugador
	velocity = Vector3.ZERO  # Resetea la velocidad para evitar bugs
	vida_actual = vida_maxima
	actualizar_barra_vida()

# Función para encontrar el menú multijugador en la escena
func buscar_menu_multijugador():
	# Primero intentamos buscar el menú por la ruta relativa
	var menu = get_parent()
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		return menu
	
	# Si no lo encontramos, buscamos en la raíz
	menu = get_node("/root").find_child("*menu_multijugador*", false, false)
	if menu and menu.has_method("colocar_jugador_en_spawn_aleatorio"):
		return menu
	
	# Si aún no lo encontramos, buscamos en toda la escena
	var nodes = get_tree().get_nodes_in_group("menu_multijugador")
	if nodes.size() > 0:
		return nodes[0]
	
	# Si no encontramos ningún menú, devolvemos null
	return null

func _physics_process(delta):	
	caminar(delta)
	move_and_slide()
	aplicar_gravedad(delta)
	saltar(delta)

func _input(event):
	mover_camara(event)
	# Detectar click medio para quitar vida
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
		recibir_dano(10)
	
	# Detectar acciones relacionadas con el arma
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
	
	# Añadir una tecla para forzar el respawn (para pruebas)
	if event is InputEventKey and event.keycode == KEY_K and event.pressed:
		respawn()
	
	if event is InputEventKey and event.keycode == KEY_ENTER and event.pressed:
		if contador == 0:
			abrir_menu()
			contador += 1  # Aumenta el contador para evitar que se repita
		else:
			cerrar_menu()
			contador = 0  # Resetea el contador para poder abrir el menú nuevamente

func abrir_menu():
	puede_abrir_menu = false
	camara_activa = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Usamos el singleton MenuManager para abrir el menú
	MenuManager.abrir_menu()

func cerrar_menu():
	camara_activa = true
	puede_abrir_menu = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	# Usamos el singleton MenuManager para cerrar el menú
	MenuManager.cerrar_menu()

func _process(delta):
	ocultar_raton()

func caminar(delta):
	var input_dir = Vector2(
		Input.get_axis("izquierda", "derecha"),
		Input.get_axis("adelante", "atras")
	)
	
	direccion = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	velocity.x = direccion.x * velocidad * delta
	velocity.z = direccion.z * velocidad * delta
	
	# Revisa si hay movimiento para dar animación a la pistola
	if input_dir != Vector2.ZERO and is_on_floor():
		pistol.play_move()
	else:
		pistol.play_idle()
	
	# Actualiza el BlendSpace2D con el vector de movimiento (input_dir)
	animation_tree.set("parameters/Strafe/blend_position", input_dir)
	
func aplicar_gravedad(delta):
	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta
		#animation_tree.set("parameters/Transition/transition_request", "Jumping")
	else:
		velocity.y = 0  # Resetea al tocar el suelo
		# Si ya cayó y no está saltando, vuelve al estado "Strafe"
		animation_tree.set("parameters/Transition/transition_request", "Strafe")

func saltar(delta):
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = FUERZA_SALTO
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
			
# Nueva función para recibir daño
func recibir_dano(cantidad: int):
	vida_actual -= cantidad
	vida_actual = max(vida_actual, 0)  # Asegura que no sea menor que 0
	actualizar_barra_vida()
	
	# Opcional: Añadir efectos cuando la vida llega a 0
	if vida_actual <= 0:
		morir()

# Actualiza la barra de vida
func actualizar_barra_vida():
	if health_bar:
		health_bar.value = vida_actual
		health_bar.max_value = vida_maxima

# Modificación a la función morir
func morir():
	emit_signal("personaje_muerto")
	print("¡Has muerto!")
	# Llamamos a respawn después de morir
	respawn()
	# También podrías añadir un temporizador si quieres un pequeño retraso
	# get_tree().create_timer(1.0).timeout.connect(respawn)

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

# Variables del chat
@onready var chat_salida: RichTextLabel = $RichTextLabel
@onready var chat_entrada: LineEdit = $CanvasLayer/Control/LineEdit
@onready var chat_text_timer: Timer = $CanvasLayer/Control/LineEdit/Timer
var chat_abierto := false


# --- VARIABLES PARA RESPAWN ---
var posicion_respawn: Vector3 = Vector3.ZERO  # Posición de respawn por defecto

# Control de si el jugador puede abrir el menú
var puede_abrir_menu: bool = true
var camara_activa: bool = true
var escena_actual : String = ""
var contador : int = 0

# Variables para sincronización en red
var ultima_posicion := Vector3.ZERO
var ultima_rotacion := Vector3.ZERO

func _enter_tree():
	# Establecer autoridad según el ID del nodo (importante para el multijugador)
	set_multiplayer_authority(str(name).to_int())

func _ready():
	# Activar o desactivar componentes según la autoridad
	if is_multiplayer_authority() or GameState.es_juego_local:
		# Esto es el jugador local
		mira.visible = true
		camara.current = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		health_bar.visible = true
		chat_entrada.hide()
	else:
		# Este es un jugador remoto
		camara.current = false
		mira.visible = false
		health_bar.visible = false
		chat_entrada.hide()
		
	# Añadir el nodo al grupo "jugador" para facilitar la detección
	add_to_group("jugador")
	animation_tree.active = true
	actualizar_barra_vida()
	posicion_respawn = global_position  # Guarda la posición inicial al cargar
	
	# Intentar encontrar el menú multijugador
	var menu = buscar_menu_multijugador()
	if menu:
		print("Menú multijugador encontrado y conectado al jugador")
	
	if GameState.menu_personaje_abierto == true and (is_multiplayer_authority() or GameState.es_juego_local):
		cerrar_menu()

# Función para procesar la entrada y movimiento, solo para el jugador local
func _physics_process(delta):
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
	
	caminar(delta)
	move_and_slide()
	aplicar_gravedad(delta)
	saltar(delta)
	
	# Sincronizar posición y rotación con otros clientes si han cambiado
	if global_position.distance_to(ultima_posicion) > 0.1 or rotation != ultima_rotacion:
		rpc("actualizar_posicion", global_position, rotation)
		ultima_posicion = global_position
		ultima_rotacion = rotation

# Función RPC para sincronizar posición con otros clientes
@rpc("unreliable_ordered")
func actualizar_posicion(pos: Vector3, rot: Vector3) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		global_position = pos
		rotation = rot

func respawn():
	if chat_abierto:
		return
	
	# Solo el jugador con autoridad puede solicitar respawn
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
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
	
	# Sincronizar el respawn con otros clientes
	rpc("sincronizar_respawn", global_position, vida_actual)

# Función para sincronizar el respawn con otros clientes
@rpc("any_peer", "reliable")
func sincronizar_respawn(pos: Vector3, nueva_vida: int) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		global_position = pos
		vida_actual = nueva_vida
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

func _input(event):
	# Solo procesar entrada para el jugador con autoridad
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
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
	
	if event is InputEventKey and event.keycode == KEY_TAB and event.pressed:
		if contador == 0:
			abrir_menu()
			contador += 1  # Aumenta el contador para evitar que se repita
		else:
			cerrar_menu()
			contador = 0  # Resetea el contador para poder abrir el menú nuevamente

	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_M and !chat_abierto:
			chat_abierto = true
			chat_entrada.visible = true
			chat_entrada.grab_focus()
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_viewport().set_input_as_handled()
			return  # Salimos para evitar que se procese otra entrada

		# Enviar mensaje si está abierto y se presiona Enter
		if event.keycode == KEY_ENTER and chat_abierto:
			_on_line_edit_text_submitted(chat_entrada.text)
			chat_abierto = false
			chat_entrada.visible = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			return
			
	if event is InputEventKey and event.keycode == KEY_ESCAPE and chat_abierto:
		chat_abierto = false
		chat_entrada.text = ""
		chat_entrada.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_viewport().set_input_as_handled()
		return


func abrir_menu():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	puede_abrir_menu = false
	camara_activa = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Usamos el singleton MenuManager para abrir el menú
	MenuManager.abrir_menu()

func cerrar_menu():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	camara_activa = true
	puede_abrir_menu = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	# Usamos el singleton MenuManager para cerrar el menú
	MenuManager.cerrar_menu()

func _process(delta):
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
	
	ocultar_raton()

func caminar(delta):
	if chat_abierto:
		velocity.x = 0
		velocity.z = 0
		return
	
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
	
	# Sincronizar animación a través de la red
	rpc("sincronizar_animacion", input_dir, is_on_floor())
	
# Sincronizar animaciones para jugadores remotos
@rpc("unreliable_ordered")
func sincronizar_animacion(input_dir: Vector2, en_suelo: bool) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		animation_tree.set("parameters/Strafe/blend_position", input_dir)
		
		if input_dir != Vector2.ZERO and en_suelo:
			pistol.play_move()
		else:
			pistol.play_idle()
	
func aplicar_gravedad(delta):
	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta
	else:
		velocity.y = 0  # Resetea al tocar el suelo
		# Si ya cayó y no está saltando, vuelve al estado "Strafe"
		animation_tree.set("parameters/Transition/transition_request", "Strafe")

func saltar(delta):
	if chat_abierto:
		return
	
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = FUERZA_SALTO
		animation_tree.set("parameters/Transition/transition_request", "Jumping")
		
		# Sincronizar salto con otros clientes
		rpc("sincronizar_salto")

@rpc("any_peer", "reliable")
func sincronizar_salto() -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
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
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	vida_actual -= cantidad
	vida_actual = max(vida_actual, 0)  # Asegura que no sea menor que 0
	actualizar_barra_vida()
	
	# Sincronizar daño con otros clientes
	rpc("sincronizar_dano", vida_actual)
	
	# Opcional: Añadir efectos cuando la vida llega a 0
	if vida_actual <= 0:
		morir()

@rpc("any_peer", "reliable")
func sincronizar_dano(nueva_vida: int) -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		vida_actual = nueva_vida
		actualizar_barra_vida()
		
		if vida_actual <= 0:
			# Solo mostrar efectos visuales de muerte para jugadores remotos,
			# el respawn real lo maneja el jugador con autoridad
			mostrar_efectos_muerte()

# Actualiza la barra de vida
func actualizar_barra_vida():
	if health_bar:
		health_bar.value = vida_actual
		health_bar.max_value = vida_maxima

# Efectos visuales para la muerte (sin respawn)
func mostrar_efectos_muerte():
	# Aquí puedes añadir efectos visuales como animaciones o partículas
	print("Jugador remoto muerto (efectos visuales)")

# Modificación a la función morir
func morir():
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		return
		
	emit_signal("personaje_muerto")
	print("¡Has muerto!")
	
	# Llamamos a respawn después de morir
	respawn()
	
	# Notificar a todos los clientes sobre la muerte
	rpc("sincronizar_muerte")

@rpc("any_peer", "reliable")
func sincronizar_muerte() -> void:
	if !is_multiplayer_authority() and !GameState.es_juego_local:
		mostrar_efectos_muerte()

@rpc("authority", "call_local")
func _set_chat_salida_text(text):
	chat_salida.add_theme_color_override("font_color", Color.BLACK)
	chat_salida.add_theme_font_size_override("font_size", 22)
	chat_salida.append_text(text + "\n")

func _on_line_edit_text_submitted(new_text: String):
	var remitente = name  # O usa otro identificador único del jugador
	var mensaje = "%s: %s" % [remitente, new_text]
	rpc("_set_chat_salida_text", mensaje)
	chat_entrada.text = ""
	chat_text_timer.start(3)

func _on_timer_timeout():
	rpc("_set_chat_salida_text", "")

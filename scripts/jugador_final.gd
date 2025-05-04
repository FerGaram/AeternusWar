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

# Añade esta variable a la sección de variables
@export var limite_y_muerte: float = -10.0  # Ajusta este valor según tu nivel


# --- NUEVAS VARIABLES PARA RESPAWN ---
var posicion_respawn: Vector3 = Vector3.ZERO  # Puedes cambiarla en el inspector o con código

func _ready():
	# Añadir el nodo al grupo "jugador" para facilitar la detección
	add_to_group("jugador")
	animation_tree.active = true
	actualizar_barra_vida()
	posicion_respawn = global_position  # Guarda la posición inicial al cargar

func respawn():
	global_position = posicion_respawn  # Teletransporta al jugador
	velocity = Vector3.ZERO  # Resetea la velocidad para evitar bugs
	
	# Resetear vida u otros estados
	vida_actual = vida_maxima
	actualizar_barra_vida()
	print("¡Respawn en posición inicial!")

func _physics_process(delta):
		# Si el jugador cae por debajo del límite Y, muere
	if global_position.y < limite_y_muerte:
		morir()
		return
	
	caminar(delta)
	move_and_slide()
	aplicar_gravedad(delta)
	saltar(delta)

func _input(event):
	mover_camara(event)
	# Detectar click derecho para quitar vida
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		recibir_dano(10)

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("disparar"):
		pistol.shoot()
	if Input.is_action_just_pressed("recargar"):
		pistol.reload()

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

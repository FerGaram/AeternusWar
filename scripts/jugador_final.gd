extends CharacterBody3D

var velocidad: int = 900
var direccion: Vector3

# Física
const GRAVEDAD: float = 98.00
const FUERZA_SALTO: float = 35.0

# Vida
var vida_maxima: int = 100
var vida_actual: int = 100

# Cámara
@export var sensibilidad: float = 0.001
@onready var camara: Camera3D = $Camera3D

# Animación (BlendSpace2D)
@onready var animation_tree: AnimationTree = $AnimationTree  # Ajusta la ruta según tu escena

# Manejo de la pistola
@onready var anim_pistol: AnimationPlayer = $PistolAnimationPlayer # Animaciones de la pistola
@onready var flash: GPUParticles3D = $Camera3D/Pistol/Flash

# HealthBar
@onready var health_bar: ProgressBar = $HealthBar

func _ready():
	animation_tree.active = true  # Activa el AnimationTree
	actualizar_barra_vida()

func _physics_process(delta):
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
	if Input.is_action_just_pressed("disparar") and anim_pistol.current_animation != "shoot":
		play_shoot_effects()

func _process(delta):
	ocultar_raton()

func play_shoot_effects():
	anim_pistol.stop()
	anim_pistol.play("shoot")
	flash.restart()
	flash.emitting = true

func caminar(delta):
	var input_dir = Vector2(
		Input.get_axis("izquierda", "derecha"),
		Input.get_axis("adelante", "atras")
	)
	
	direccion = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	velocity.x = direccion.x * velocidad * delta
	velocity.z = direccion.z * velocidad * delta
	
	# Revisa si hay movimiento para dar animación a la pistola
	if anim_pistol.current_animation == "shoot":
		pass
	elif input_dir != Vector2.ZERO and is_on_floor():
		anim_pistol.play("move")
	else:
		anim_pistol.play("idle")
	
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

# Función opcional para cuando mueres
func morir():
	print("¡Has muerto!")
	# Aquí puedes añadir lógica para reiniciar el nivel o mostrar un menú de game over

extends Area3D

# Vacío o zona de muerte mejorada
class_name Vacio

# Opción para activar monitoreo continuo
@export var monitoreo_continuo: bool = true
@export var limite_y: float = -50.0  # Ajusta este valor según tu nivel

func _ready():
	# Conectamos la señal body_entered
	body_entered.connect(_on_body_entered)
	
	# Aseguramos que la detección esté activada
	monitoring = true
	monitorable = true
	
	print("Área de vacío inicializada. Monitoreo continuo: ", monitoreo_continuo)

func _physics_process(_delta):
	# Si el monitoreo continuo está activado, verificamos la posición Y
	if monitoreo_continuo:
		var jugadores = get_tree().get_nodes_in_group("jugador")
		for jugador in jugadores:
			if jugador.global_position.y < limite_y:
				print("¡Jugador detectado por debajo del límite Y!")
				if jugador.has_method("morir"):
					jugador.morir()

func _on_body_entered(body: Node3D) -> void:
	# Verificamos si el cuerpo es el jugador
	if body.is_in_group("jugador") or body.name == "Jugador":
		print("¡Jugador cayó al vacío! (Detectado por señal body_entered)")
		# Si el jugador tiene la función "morir", la llamamos
		if body.has_method("morir"):
			body.morir()

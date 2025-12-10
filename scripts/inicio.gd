extends Control

# Ruta del archivo de configuración
const CONFIG_PATH = "user://config.cfg"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		get_tree().change_scene_to_file("res://escenas/menu.tscn")

func _ready():
	# Configurar pantalla completa
	var config = ConfigFile.new()
	config.load(CONFIG_PATH)
	# Cargar valor previo de fullscreen (o false si no existe)
	var was_full = config.get_value("Ajustes", "Fullscreen", false)
	var window = get_window()
	if (was_full):
		# Pantalla completa
		window.set_mode(Window.MODE_FULLSCREEN)
	else:
		# Volver a ventana normal (no minimizar)
		window.set_mode(Window.MODE_WINDOWED)

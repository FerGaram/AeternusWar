extends Control

@onready var slider = $VBoxContainer/HSlider
@onready var label = $VBoxContainer/porcentaje
@onready var slider2 = $VBoxContainer2/HSlider2
@onready var label2 = $"VBoxContainer2/porcentaje-musica"
@onready var slider3 = $VBoxContainer3/HSlider3  
@onready var label3 = $VBoxContainer3/calidad
@onready var option_idioma = $VBoxContainer4/OptionButton  

const CONFIG_PATH = "user://config.cfg"
var quality_presets = ["Bajos", "Medios", "Altos"]
var idiomas = ["Inglés", "Español"]

func _on_buttonatras_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file("res://escenas/menu.tscn")

func _on_h_slider_value_changed(value: float) -> void:
	label.text = str(int(value)) + "%"
	_save_config("Volumen", value)

func _on_h_slider_2_value_changed(value: float) -> void:
	label2.text = str(int(value)) + "%"
	_save_config("VolumenMusica", value)

func _on_h_slider_3_value_changed(value: float) -> void:
	var quality_level = int(value)
	label3.text = "Calidad: " + quality_presets[quality_level]
	_save_config("CalidadGraficos", float(quality_level))

func _ready() -> void:
	get_window().mode = Window.MODE_FULLSCREEN
	var config = ConfigFile.new()
	var _error = config.load(CONFIG_PATH)  # Variable renombrada con _
	
	option_idioma.clear()
	for idioma in idiomas:
		option_idioma.add_item(idioma)
	
	if config.has_section_key("Ajustes", "Idioma"):
		var idioma_index = config.get_value("Ajustes", "Idioma", 0)
		option_idioma.selected = idioma_index
	else:
		option_idioma.selected = 0  # Valor por defecto: primer idioma
	
	if not option_idioma.is_connected("item_selected",Callable(self, "_on_option_button_item_selected")):
		option_idioma.connect("item_selected", Callable(self, "_on_option_button_item_selected"))

	# Configurar slider3
	slider3.min_value = 0
	slider3.max_value = 2
	slider3.step = 1
	slider3.ticks_on_borders = true
	
	# Cargar valores
	_load_slider_value(config, slider, "Volumen", 100.0)
	_load_slider_value(config, slider2, "VolumenMusica", 100.0)
	_load_slider_value(config, slider3, "CalidadGraficos", 1.0)
	
	# Conexión de señales única
	if not slider.is_connected("value_changed", Callable(self, "_on_h_slider_value_changed")):
		slider.connect("value_changed", Callable(self, "_on_h_slider_value_changed"))
	
	if not slider2.is_connected("value_changed", Callable(self, "_on_h_slider_2_value_changed")):
		slider2.connect("value_changed", Callable(self, "_on_h_slider_2_value_changed"))
	
	if not slider3.is_connected("value_changed", Callable(self, "_on_h_slider_3_value_changed")):
		slider3.connect("value_changed", Callable(self, "_on_h_slider_3_value_changed"))
	
	# Actualizar labels
	_on_h_slider_value_changed(slider.value)
	_on_h_slider_2_value_changed(slider2.value)
	_on_h_slider_3_value_changed(slider3.value)

func _save_config(key: String, value: float) -> void:
	var config = ConfigFile.new()
	config.load(CONFIG_PATH)
	config.set_value("Ajustes", key, value)
	config.save(CONFIG_PATH)

# Parámetro renombrado para evitar shadowing
func _load_slider_value(config: ConfigFile, target_slider: HSlider, key: String, default: float) -> void:
	if config.has_section_key("Ajustes", key):
		target_slider.value = config.get_value("Ajustes", key, default)
	else:
		target_slider.value = default


func _on_option_button_item_selected(index: int) -> void:
	_save_config("Idioma", float(index))
	print("Idioma seleccionado:", idiomas[index])
	
func _on_cerrar_menu():
	# Lógica para manejar el cierre del menú
	print("El menú se ha cerrado.")


func _on_return_game_pressed() -> void:
	MenuManager.cerrar_menu()

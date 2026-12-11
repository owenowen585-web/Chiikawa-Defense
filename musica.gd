extends TextureRect

const RUTA_CONFIG_MUSICA: String = "user://config_musica.cfg"
const SECCION_MUSICA: String = "musica"

const NIVELES_NOMBRE: Array[String] = [
	"Silencio",
	"Bajo",
	"Normal",
	"Alto",
	"Súper Alto"
]

const NIVELES_DB: Array[float] = [
	-80.0, # 0: Silencio
	-18.0, # 1: Bajo
	-6.0,  # 2: Normal
	0.0,   # 3: Alto
	6.0    # 4: Súper Alto
]

var niveles_actuales: Dictionary = {
	"combate": 2,
	"menu": 2,
	"noche": 2
}

var _sincronizando_ui: bool = false
var _nodo_retorno: CanvasItem = null
var _contexto_apertura: String = "menu"

@onready var slider_combate: Range = _buscar_slider(["Combate", "combate", "SliderCombate", "HSliderCombate"])
@onready var slider_menu: Range = _buscar_slider(["Menu", "menu", "SliderMenu", "HSliderMenu"])
@onready var slider_noche: Range = _buscar_slider(["Noche", "noche", "SliderNoche", "HSliderNoche"])

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cargar_configuracion_musica()
	_configurar_rangos_sliders()
	_sincronizar_sliders_con_niveles()
	_aplicar_todos_los_niveles()

	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)

func abrir_desde(origen: CanvasItem = null, contexto: String = "") -> void:
	_nodo_retorno = origen
	if contexto != "":
		_contexto_apertura = contexto
	elif origen != null and ("pausa" in origen.name.to_lower() or origen.has_method("restaurar_popups_fondo")):
		_contexto_apertura = "pausa"
	else:
		_contexto_apertura = "menu"
	show()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		guardar_configuracion_musica()

func _on_visibility_changed() -> void:
	if visible:
		cargar_configuracion_musica()
		_sincronizar_sliders_con_niveles()
		_aplicar_todos_los_niveles()
	else:
		guardar_configuracion_musica()

func _buscar_slider(nombres: Array[String]) -> Range:
	for nombre in nombres:
		var encontrado := find_child(nombre, true, false)
		if encontrado and encontrado is Range:
			return encontrado
	return null

func _configurar_rangos_sliders() -> void:
	for slider in [slider_combate, slider_menu, slider_noche]:
		if slider:
			slider.min_value = 0.0
			slider.max_value = 4.0
			slider.step = 1.0
			if slider is Slider:
				slider.tick_count = 5
				slider.ticks_on_borders = true
				slider.rounded = true

func _sincronizar_sliders_con_niveles() -> void:
	_sincronizando_ui = true
	if slider_combate:
		slider_combate.value = float(niveles_actuales["combate"])
	if slider_menu:
		slider_menu.value = float(niveles_actuales["menu"])
	if slider_noche:
		slider_noche.value = float(niveles_actuales["noche"])
	_sincronizando_ui = false

func _aplicar_todos_los_niveles() -> void:
	for categoria in ["combate", "menu", "noche"]:
		_aplicar_nivel_categoria(categoria, int(niveles_actuales[categoria]))

func _aplicar_volumen_categoria(categoria: String, valor: float) -> void:
	var nivel := clampi(int(round(valor)), 0, NIVELES_NOMBRE.size() - 1)
	niveles_actuales[categoria] = nivel
	_aplicar_nivel_categoria(categoria, nivel)

	if not _sincronizando_ui:
		guardar_configuracion_musica()
		print("🔊 Música [", categoria, "] -> Nivel ", nivel, " (", NIVELES_NOMBRE[nivel], ")")

func _aplicar_nivel_categoria(categoria: String, nivel: int) -> void:
	nivel = clampi(nivel, 0, NIVELES_NOMBRE.size() - 1)

	var mg := get_node_or_null("/root/MusicaGlobal")
	if mg and mg.has_method("establecer_nivel_categoria"):
		mg.establecer_nivel_categoria(categoria, nivel)

	var bus_idx := _obtener_bus_para_categoria(categoria)
	if bus_idx != -1:
		if nivel == 0:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, NIVELES_DB[nivel])

	var prop_datos := "volumen_" + categoria
	if prop_datos in DatosGlobales:
		DatosGlobales.set(prop_datos, nivel)

func _obtener_bus_para_categoria(categoria: String) -> int:
	var nombres_candidatos: Array[String] = []
	match categoria:
		"combate":
			nombres_candidatos = ["Combate", "Combat", "MusicaCombate", "Music", "Master"]
		"menu":
			nombres_candidatos = ["Menu", "Menú", "MusicaMenu", "Music", "Master"]
		"noche":
			nombres_candidatos = ["Noche", "Night", "MusicaNoche", "Music", "Master"]

	for nombre_bus in nombres_candidatos:
		var idx := AudioServer.get_bus_index(nombre_bus)
		if idx != -1:
			return idx
	return 0

func guardar_configuracion_musica() -> void:
	var cfg := ConfigFile.new()
	for categoria in ["combate", "menu", "noche"]:
		cfg.set_value(SECCION_MUSICA, categoria, int(niveles_actuales[categoria]))
	cfg.save(RUTA_CONFIG_MUSICA)

func cargar_configuracion_musica() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_CONFIG_MUSICA) == OK:
		for categoria in ["combate", "menu", "noche"]:
			var por_defecto := int(niveles_actuales[categoria])
			niveles_actuales[categoria] = clampi(
				int(cfg.get_value(SECCION_MUSICA, categoria, por_defecto)),
				0,
				NIVELES_NOMBRE.size() - 1
			)

func _on_combate_value_changed(value: float) -> void:
	_aplicar_volumen_categoria("combate", value)

func _on_menu_value_changed(value: float) -> void:
	_aplicar_volumen_categoria("menu", value)

func _on_noche_value_changed(value: float) -> void:
	_aplicar_volumen_categoria("noche", value)

func _on_regresar_pressed() -> void:
	guardar_configuracion_musica()
	hide()
	if _contexto_apertura == "pausa" and is_instance_valid(_nodo_retorno):
		_nodo_retorno.show()
	_nodo_retorno = null
	_contexto_apertura = "menu"

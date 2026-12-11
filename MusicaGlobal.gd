extends Node

const RUTA_CONFIG_MUSICA: String = "user://config_musica.cfg"
const SECCION_MUSICA: String = "musica"

const RUTAS_PISTAS: Dictionary = {
	"noche": "res://Assets/Musica/noche.mp3",
	"combate": "res://Assets/Musica/pelea.mp3",
	"menu": "res://Assets/Musica/menu.mp3"
}

const NIVELES_DB: Array[float] = [
	-80.0, # 0: Silencio
	-18.0, # 1: Bajo
	-6.0,  # 2: Normal (por defecto)
	0.0,   # 3: Alto
	6.0    # 4: Súper Alto
]

var niveles_actuales: Dictionary = {
	"combate": 2,
	"menu": 2,
	"noche": 2
}

var categoria_actual: String = ""
var _player: AudioStreamPlayer = null
var _streams_cache: Dictionary = {}
var _ultima_escena_vista: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.name = "ReproductorMusica"
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)

	if not _player.finished.is_connected(_on_player_finished):
		_player.finished.connect(_on_player_finished)

	cargar_niveles_guardados()
	_cargar_streams()
	call_deferred("_evaluar_escena_actual")

	if get_tree() and not get_tree().scene_changed.is_connected(_on_scene_changed):
		get_tree().scene_changed.connect(_on_scene_changed)

func _process(delta: float) -> void:
	var escena := get_tree().current_scene if get_tree() else null
	if escena != null and escena != _ultima_escena_vista:
		_ultima_escena_vista = escena
		_evaluar_escena_actual()

	if _player and _player.stream != null and not _player.playing and categoria_actual != "":
		_player.play()

func _cargar_streams() -> void:
	for categoria in RUTAS_PISTAS.keys():
		var ruta: String = RUTAS_PISTAS[categoria]
		if ResourceLoader.exists(ruta):
			var stream := load(ruta) as AudioStream
			if stream:
				if "loop" in stream:
					stream.loop = true
				_streams_cache[categoria] = stream
			else:
				push_warning("No se pudo cargar el stream de audio: " + ruta)
		else:
			push_warning("No existe el archivo de música: " + ruta)

func cargar_niveles_guardados() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_CONFIG_MUSICA) == OK:
		for categoria in ["combate", "menu", "noche"]:
			niveles_actuales[categoria] = clampi(
				int(cfg.get_value(SECCION_MUSICA, categoria, 2)),
				0,
				NIVELES_DB.size() - 1
			)
	else:
		niveles_actuales = {
			"combate": 2,
			"menu": 2,
			"noche": 2
		}

func establecer_nivel_categoria(categoria: String, nivel: int) -> void:
	if not niveles_actuales.has(categoria):
		return
	niveles_actuales[categoria] = clampi(nivel, 0, NIVELES_DB.size() - 1)
	if categoria == categoria_actual:
		_aplicar_volumen_categoria(categoria_actual)

func aplicar_niveles_desde_externo(nuevos_niveles: Dictionary) -> void:
	for categoria in ["combate", "menu", "noche"]:
		if nuevos_niveles.has(categoria):
			niveles_actuales[categoria] = clampi(int(nuevos_niveles[categoria]), 0, NIVELES_DB.size() - 1)
	if categoria_actual != "":
		_aplicar_volumen_categoria(categoria_actual)

func _aplicar_volumen_categoria(categoria: String) -> void:
	if not _player:
		return
	var nivel: int = clampi(int(niveles_actuales.get(categoria, 2)), 0, NIVELES_DB.size() - 1)
	if nivel == 0:
		_player.volume_db = -80.0
	else:
		_player.volume_db = NIVELES_DB[nivel]

func _on_scene_changed() -> void:
	call_deferred("_evaluar_escena_actual")

func _evaluar_escena_actual() -> void:
	var escena := get_tree().current_scene if get_tree() else null
	if not escena:
		return

	_ultima_escena_vista = escena
	var ruta_escena := escena.scene_file_path.to_lower()
	var nombre_escena := escena.name.to_lower()
	var script_escena := ""
	if escena.get_script() != null:
		script_escena = escena.get_script().resource_path.to_lower()

	var nueva_categoria := ""

	if "menu_inicial" in ruta_escena or "menu" in ruta_escena or "menu" in nombre_escena:
		nueva_categoria = "menu"
	elif "combate" in ruta_escena or "combate" in nombre_escena:
		nueva_categoria = "combate"
	elif "noche" in ruta_escena or "inicio" in ruta_escena or "final" in ruta_escena \
		or "noche" in nombre_escena or "inicio" in nombre_escena or "final" in nombre_escena \
		or "noche.gd" in script_escena:
		nueva_categoria = "noche"

	if nueva_categoria == "":
		categoria_actual = ""
		if _player and _player.playing:
			_player.stop()
		return

	var cambio_pista := (nueva_categoria != categoria_actual)
	categoria_actual = nueva_categoria
	_aplicar_volumen_categoria(categoria_actual)

	if _streams_cache.has(categoria_actual):
		var stream_objetivo: AudioStream = _streams_cache[categoria_actual]
		if cambio_pista or _player.stream != stream_objetivo:
			_player.stream = stream_objetivo
			_player.play()
			print("🎵 Reproduciendo música [", categoria_actual, "] en ", escena.scene_file_path)
		elif not _player.playing:
			_player.play()

func _on_player_finished() -> void:
	if categoria_actual != "" and _player and _player.stream != null:
		_player.play()

extends Node2D

# --- VARIABLES DE CONTROL DE INICIO ---
var juego_iniciado: bool = false
var partida_iniciada: bool = false # Requerido por el script del monstruo

# --- VARIABLES DE TIEMPO ---
var tiempo_restante: float = 120.0  # Tiempo del nivel (2 minutos)

# Control de la generación pasiva de comida
var acumulador_tiempo_comida: float = 0.0
const INTERVALO_COMIDA: float = 1.0        
const CANTIDAD_COMIDA_PASIVA: int = 4  

# --- CONTROL DE DAÑO POR SEGUNDO (DPS) ---
var acumulador_tiempo_daño: float = 0.0
const INTERVALO_DAÑO: float = 1.0 # Cada 1 segundo se aplica daño

# --- SISTEMA DE INVOCACIÓN Y CARRILES ---
const ESCENAS_PERSONAJES = {
	"chiikawa": preload("res://chikawa.tscn"),
	"hachiware": preload("res://hachiware.tscn"),
	"kurimanju": preload("res://kurimanju.tscn"),
	"momonga": preload("res://momonga.tscn"),
	"rakko": preload("res://rakko.tscn"),
	"usagi": preload("res://usagi.tscn")
}

var carriles: Array[Vector2] = [
	Vector2(404, 420), 
	Vector2(404, 500), 
	Vector2(404, 585)  
]

var carril_actual: int = 0
var personajes_activos: int = 0
const MAX_PERSONAJES: int = 6

const COSTOS_PERSONAJES = {
	"chiikawa": 30,
	"hachiware": 45,
	"usagi": 60,
	"kurimanju": 90,
	"momonga": 105,
	"rakko": 120
}

# --- PRECARGA EN SEGUNDO PLANO DE LA ESCENA NOCHE ---
const RUTA_ESCENA_NOCHE: String = "res://noche.tscn"
var _precarga_noche_iniciada: bool = false
var _precarga_noche_lista: bool = false

# --- REFERENCIAS A NODOS EN LA ESCENA ---
@onready var label_contador: Label = $Reloj/contador
@onready var label_comida: Label = $tablero/Comida
@onready var label_dia: Label = $tablero/Dia
@onready var label_monedas: Label = $tablero/Monedas 

# --- REFERENCIAS A LAS TARJETAS EN EL TABLERO ---
@onready var tarjeta_chiikawa: Control = $tablero/Chiikawa
@onready var tarjeta_hachiware: Control = $tablero/Hachiware
@onready var tarjeta_usagi: Control = $tablero/Usagi
@onready var tarjeta_kurimanju: Control = $"tablero/Kuri-Manju"
@onready var tarjeta_momonga: Control = $tablero/Momonga
@onready var tarjeta_rakko: Control = $tablero/Rakko

@onready var casa: Node = get_node_or_null("Casa") 
var moustro: Node = null # Se instanciará dinámicamente

# Referencia al popup de elección de enemigo, derrota, victoria y tutorial
@onready var popup_eleccion: Control = get_node_or_null("PopupEleccion")
@onready var popup_derrota: Control = get_node_or_null("PopupDerrota")
@onready var popup_victoria: Control = get_node_or_null("PopupVictoria")
@onready var tuto_combate: Control = get_node_or_null("TutoCombate")

const POSICION_DETENCION_CASA: float = 460.0

func _ready() -> void:
	juego_iniciado = false
	partida_iniciada = false
	
	# Guardamos en DatosGlobales la vida exacta con la que inició este día/pantalla
	if DatosGlobales.vida_actual_casa > 0.0:
		DatosGlobales.vida_casa_inicio_combate = DatosGlobales.vida_actual_casa
	else:
		if DatosGlobales.vida_casa_inicio_combate > 0.0:
			DatosGlobales.vida_actual_casa = DatosGlobales.vida_casa_inicio_combate
		else:
			DatosGlobales.vida_actual_casa = DatosGlobales.vida_max_casa
			DatosGlobales.vida_casa_inicio_combate = DatosGlobales.vida_max_casa
			
	actualizar_interfaz_comida()
	actualizar_interfaz_dia()
	actualizar_interfaz_monedas()
	actualizar_estado_tarjetas()
	
	if tuto_combate:
		tuto_combate.hide()
	if popup_derrota:
		popup_derrota.hide()
	if popup_victoria:
		popup_victoria.hide()
		
	# Si el jugador salió y vuelve a entrar y el combate ya había terminado, mostramos victoria directo
	if DatosGlobales.combate_terminado:
		if DatosGlobales.dia_actual >= 10:
			get_tree().change_scene_to_file("res://final.tscn")
			return
		_iniciar_precarga_noche()
		if popup_eleccion: popup_eleccion.hide()
		if popup_victoria: popup_victoria.show()
		print("🏆 Mostrando PopupVictoria guardado previamente...")
		return
		
	# En Día 1 mostramos primero $TutoCombate y ocultamos PopupEleccion hasta que presionen Continuar
	if DatosGlobales.dia_actual == 1 and tuto_combate:
		if popup_eleccion:
			popup_eleccion.hide()
		tuto_combate.show()
		if tuto_combate.has_method("_actualizar_boton_pausa"):
			tuto_combate._actualizar_boton_pausa()
		print("📘 Mostrando $TutoCombate antes de PopupEleccion...")
		return
		
	if popup_eleccion:
		popup_eleccion.show()
		print("📦 Mostrando PopupEleccion al iniciar el combate. Esperando selección...")
	
	print("¡Combate en espera hasta cerrar el popup!")

# --- ATAJOS DE PRUEBAS: CTRL + ESPACIO (VICTORIA) | CTRL + SHIFT (DERROTA) ---
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and event.ctrl_pressed:
			print("🛠️ [PRUEBAS] ¡Atajo Ctrl + Espacio activado! Finalizando el día instantáneamente...")
			ganar_combate_sobrevivir()
		elif (event.keycode == KEY_SHIFT and event.ctrl_pressed) or (event.keycode == KEY_CTRL and event.shift_pressed):
			print("🛠️ [PRUEBAS] ¡Atajo Ctrl + Shift activado! Simulando derrota instantánea...")
			DatosGlobales.vida_actual_casa = 0.0
			derrota_casa()

func _process(delta: float) -> void:
	if not juego_iniciado or not partida_iniciada:
		return

	# Verificación de que la vida del monstruo haya llegado a 0
	if is_instance_valid(moustro) and "vida_actual" in moustro and moustro.vida_actual <= 0:
		ganar_combate_sobrevivir()
		return

	if tiempo_restante > 0:
		tiempo_restante -= delta
		if tiempo_restante <= 0:
			tiempo_restante = 0
			ganar_combate_sobrevivir()
		actualizar_texto_reloj()
	
	acumulador_tiempo_comida += delta
	if acumulador_tiempo_comida >= INTERVALO_COMIDA:
		acumulador_tiempo_comida = 0.0
		sumar_comida(CANTIDAD_COMIDA_PASIVA)
		
	acumulador_tiempo_daño += delta
	if acumulador_tiempo_daño >= INTERVALO_DAÑO:
		acumulador_tiempo_daño = 0.0
		ejecutar_ciclo_daño_por_segundo()
		
	actualizar_interfaz_monedas()
	
	if get_tree():
		personajes_activos = get_tree().get_nodes_in_group("personajes").size()
		actualizar_estado_tarjetas()

# --- ACTUALIZAR OSCURECIDO DE TARJETAS SEGÚN LÍMITE DE 6 Y COMIDA ---
func actualizar_estado_tarjetas() -> void:
	var color_bloqueo = Color("00000094")
	var limite_alcanzado = (personajes_activos >= MAX_PERSONAJES)
	
	var tarjetas_por_personaje = {
		"chiikawa": tarjeta_chiikawa,
		"hachiware": tarjeta_hachiware,
		"usagi": tarjeta_usagi,
		"kurimanju": tarjeta_kurimanju,
		"momonga": tarjeta_momonga,
		"rakko": tarjeta_rakko
	}
	
	for nombre_personaje in tarjetas_por_personaje.keys():
		var tarjeta = tarjetas_por_personaje[nombre_personaje]
		if not is_instance_valid(tarjeta):
			continue
			
		var overlay: ColorRect = tarjeta.get_node_or_null("Oscurecer")
		if not overlay:
			overlay = ColorRect.new()
			overlay.name = "Oscurecer"
			overlay.color = color_bloqueo
			overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tarjeta.add_child(overlay)
			
		overlay.size = tarjeta.size
		overlay.color = color_bloqueo
		
		var costo = COSTOS_PERSONAJES.get(nombre_personaje, 30)
		var sin_comida_suficiente = (DatosGlobales.comida_actual < costo)
		
		overlay.visible = (limite_alcanzado or sin_comida_suficiente)

# --- PRECARGA Y TRANSICIÓN A NOCHE ---
func _iniciar_precarga_noche() -> void:
	if _precarga_noche_iniciada or _precarga_noche_lista:
		return
	if not ResourceLoader.exists(RUTA_ESCENA_NOCHE):
		push_warning("⚠️ No existe la escena para precargar: " + RUTA_ESCENA_NOCHE)
		return
	var err = ResourceLoader.load_threaded_request(RUTA_ESCENA_NOCHE)
	if err == OK:
		_precarga_noche_iniciada = true
		print("🌙 Precargando escena noche en segundo plano...")

func cambiar_a_escena_noche_precargada() -> void:
	if not ResourceLoader.exists(RUTA_ESCENA_NOCHE):
		get_tree().change_scene_to_file(RUTA_ESCENA_NOCHE)
		return

	if not _precarga_noche_iniciada and not _precarga_noche_lista:
		_iniciar_precarga_noche()

	var progreso: Array = []
	var estado = ResourceLoader.load_threaded_get_status(RUTA_ESCENA_NOCHE, progreso)

	if estado == ResourceLoader.THREAD_LOAD_LOADED:
		var escena_packed: PackedScene = ResourceLoader.load_threaded_get(RUTA_ESCENA_NOCHE)
		_precarga_noche_lista = true
		if escena_packed:
			get_tree().change_scene_to_packed(escena_packed)
			return

	var escena_esperada = ResourceLoader.load_threaded_get(RUTA_ESCENA_NOCHE)
	if escena_esperada is PackedScene:
		get_tree().change_scene_to_packed(escena_esperada)
	else:
		get_tree().change_scene_to_file(RUTA_ESCENA_NOCHE)

# --- FUNCIÓN QUE INSTANCIA EL ENEMIGO SEGÚN LA SELECCIÓN DEL POPUP ---
func comenzar_combate() -> void:
	juego_iniciado = true
	partida_iniciada = true
	
	var escena_a_cargar = ""
	var es_facil: bool = false
	
	if DatosGlobales.tipo_seleccion_elegida == "facil":
		escena_a_cargar = "res://facil.tscn"
		es_facil = true
	elif DatosGlobales.tipo_seleccion_elegida == "dificil":
		var num_d = DatosGlobales.indice_dificil_elegido
		escena_a_cargar = "res://dificil_" + str(num_d) + ".tscn"
	elif DatosGlobales.tipo_seleccion_elegida == "especial_5":
		escena_a_cargar = "res://5.tscn"
	elif DatosGlobales.tipo_seleccion_elegida == "especial_10":
		escena_a_cargar = "res://10.tscn"
		
	if escena_a_cargar != "":
		var packed_enemigo = load(escena_a_cargar)
		if packed_enemigo:
			moustro = packed_enemigo.instantiate()
			
			if es_facil:
				moustro.position = Vector2(1685.0, 520.0)
			else:
				moustro.position = Vector2(1600.0, 380.0)
			
			add_child(moustro)
			
			if es_facil and moustro.has_node("AnimatedSprite2D"):
				var anim_sprite = moustro.get_node("AnimatedSprite2D")
				var anim_nombre = str(DatosGlobales.indice_facil_elegido)
				if anim_sprite.sprite_frames.has_animation(anim_nombre):
					anim_sprite.play(anim_nombre)
					print("🎬 Animación fácil activada: ", anim_nombre)
					
			var tipo_actual = DatosGlobales.tipo_elemental_elegido
			var n_papel = moustro.get_node_or_null("Papel")
			var n_roca = moustro.get_node_or_null("Roca")
			var n_tijeras = moustro.get_node_or_null("Tijeras")
			
			if n_papel: n_papel.visible = (tipo_actual == "papel")
			if n_roca: n_roca.visible = (tipo_actual == "roca")
			if n_tijeras: n_tijeras.visible = (tipo_actual == "tijeras")
			
			print("👾 Monstruo instanciado desde: ", escena_a_cargar, " en posición: ", moustro.position, " con tipo: ", tipo_actual)

	_iniciar_precarga_noche()
	print("🚀 ¡Popup cerrado! Comienza oficialmente el avance del monstruo y el tiempo.")

func actualizar_texto_reloj() -> void:
	var minutos: int = int(tiempo_restante) / 60
	var segundos: int = int(tiempo_restante) % 60
	if label_contador:
		label_contador.text = "%02d:%02d" % [minutos, segundos]

func sumar_comida(cantidad: int) -> void:
	DatosGlobales.comida_actual += cantidad
	actualizar_interfaz_comida()
	actualizar_estado_tarjetas()

func gastar_comida(cantidad: int) -> bool:
	if DatosGlobales.comida_actual >= cantidad:
		DatosGlobales.comida_actual -= cantidad
		actualizar_interfaz_comida()
		actualizar_estado_tarjetas()
		return true
	return false

func actualizar_interfaz_comida() -> void:
	if label_comida:
		label_comida.text = str(DatosGlobales.comida_actual)

func actualizar_interfaz_dia() -> void:
	if label_dia:
		label_dia.text = "Día " + str(DatosGlobales.dia_actual)

func actualizar_interfaz_monedas() -> void:
	if label_monedas:
		label_monedas.text = str(DatosGlobales.monedas_actuales)

func sumar_monedas(cantidad: int) -> void:
	DatosGlobales.monedas_actuales += cantidad
	actualizar_interfaz_monedas()

# --- SISTEMA DE DAÑO POR SEGUNDO (DPS) ---
func ejecutar_ciclo_daño_por_segundo() -> void:
	if not is_instance_valid(moustro):
		return

	if "esta_atacando" in moustro and moustro.esta_atacando and moustro.position.x <= POSICION_DETENCION_CASA:
		if casa and casa.has_method("recibir_danio"):
			casa.recibir_danio(25.0) 
			
			if DatosGlobales.vida_actual_casa <= 0:
				derrota_casa()

	if get_tree():
		var personajes_en_combate = get_tree().get_nodes_in_group("personajes")
		for personaje in personajes_en_combate:
			if personaje.esta_atacando:
				var daño_base = DatosGlobales.obtener_stat_actual(personaje.nombre_personaje, "ataque")
				
				var tipo_personaje = DatosGlobales.STATS_BASE_PERSONAJES[personaje.nombre_personaje]["tipo"]
				var tipo_monstruo = DatosGlobales.tipo_elemental_elegido
				var multiplicador_daño = 1.0
				
				if (tipo_personaje == "papel" and tipo_monstruo == "roca") or \
					 (tipo_personaje == "roca" and tipo_monstruo == "tijeras") or \
					 (tipo_personaje == "tijeras" and tipo_monstruo == "papel"):
					multiplicador_daño = 1.5 
				
				var daño_final = daño_base * multiplicador_daño
				
				if moustro.has_method("recibir_danio"):
					var estaba_roto_antes = moustro.get("escudo_roto") if "escudo_roto" in moustro else false
					
					moustro.recibir_danio(daño_final)
					
					var esta_roto_ahora = moustro.get("escudo_roto") if "escudo_roto" in moustro else false
					if not estaba_roto_antes and esta_roto_ahora:
						activar_stun_y_retroceso_monstruo()

	if is_instance_valid(moustro) and moustro.has_node("ataque"):
		var areas_tocadas = moustro.get_node("ataque").get_overlapping_areas()
		for area in areas_tocadas:
			if area.name == "cuerpo":
				var personaje_en_rango = area.get_parent()
				if personaje_en_rango and personaje_en_rango.is_in_group("personajes"):
					if personaje_en_rango.has_method("recibir_danio"):
						var stats_enemigo = DatosGlobales.obtener_stats_enemigo_actual()
						var daño_del_monstruo = stats_enemigo["ataque"]
						personaje_en_rango.recibir_danio(daño_del_monstruo, DatosGlobales.tipo_elemental_elegido)

# --- STUN, RETROCESO Y RECUPERACIÓN DE ESCUDO ---
func activar_stun_y_retroceso_monstruo() -> void:
	print("🛡️ ¡Escudo roto! Aplicando retroceso y aturdimiento de 5 segundos.")
	
	moustro.position.x += 150.0
	if "esta_atacando" in moustro: moustro.esta_atacando = false
	if "velocidad" in moustro: moustro.velocidad = 0.0 
	
	if get_tree():
		var timer = get_tree().create_timer(5.0)
		await timer.timeout
	
	if is_instance_valid(moustro):
		var stats_enemigo = DatosGlobales.obtener_stats_enemigo_actual()
		if "velocidad" in moustro: moustro.velocidad = 35.0 
		if "escudo_max" in moustro: moustro.escudo_actual = moustro.escudo_max
		if "escudo_roto" in moustro: moustro.escudo_roto = false
		if moustro.has_method("actualizar_barras"):
			moustro.actualizar_barras()
		print("⚡ ¡El monstruo se recuperó y regeneró su escudo!")

# --- CONDICIONES DE FIN DE PARTIDA ---
func derrota_casa() -> void:
	print("💀 ¡La casa fue destruida! Mostrando popup de derrota...")
	juego_iniciado = false
	partida_iniciada = false
	
	if popup_derrota:
		popup_derrota.show()

func ganar_combate_sobrevivir() -> void:
	juego_iniciado = false
	partida_iniciada = false
	
	# Marcamos en datos globales que la pelea terminó para recordarlo si se sale del juego
	DatosGlobales.combate_terminado = true
	DatosGlobales.guardar_partida()
	
	if DatosGlobales.dia_actual >= 10:
		print("🎉 ¡Día 10 completado! Pasando a la escena final...")
		if get_tree():
			get_tree().change_scene_to_file("res://final.tscn")
		return
	
	_iniciar_precarga_noche()
	print("☀️ ¡Combate terminado con éxito! Mostrando PopupVictoria...")
	if popup_victoria:
		if popup_victoria.has_method("calcular_y_mostrar_estadisticas"):
			popup_victoria.calcular_y_mostrar_estadisticas()
		popup_victoria.show()

# --- INVOCACIONES ---
func _on_button_pressed() -> void:
	pass

func intentar_invocar(nombre_personaje: String) -> void:
	if not juego_iniciado:
		print("¡No puedes invocar personajes mientras el popup está abierto!")
		return

	if personajes_activos >= MAX_PERSONAJES:
		print("¡Límite de 6 personajes alcanzado!")
		return
		
	if not ESCENAS_PERSONAJES.has(nombre_personaje):
		return
		
	var costo = COSTOS_PERSONAJES.get(nombre_personaje, 30)
	
	if gastar_comida(costo):
		var personaje_escena = ESCENAS_PERSONAJES[nombre_personaje]
		var personaje_instancia = personaje_escena.instantiate()
		
		personaje_instancia.nombre_personaje = nombre_personaje
		personaje_instancia.add_to_group("personajes")
		
		personaje_instancia.global_position = carriles[carril_actual]
		carril_actual = (carril_actual + 1) % 3
		
		add_child(personaje_instancia)
		personajes_activos += 1
		actualizar_estado_tarjetas()
	else:
		print("No hay suficiente comida para invocar a ", nombre_personaje)

func _on_chiikawa_pressed() -> void:
	intentar_invocar("chiikawa")

func _on_hachiware_pressed() -> void:
	intentar_invocar("hachiware")

func _on_usagi_pressed() -> void:
	intentar_invocar("usagi")

func _on_kuri_manju_pressed() -> void:
	intentar_invocar("kurimanju")

func _on_momonga_pressed() -> void:
	intentar_invocar("momonga")

func _on_rakko_pressed() -> void:
	intentar_invocar("rakko")

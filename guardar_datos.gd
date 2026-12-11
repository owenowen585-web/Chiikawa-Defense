extends TextureRect

var popup_origen: CanvasItem = null
var tipo_origen: String = "" # "pausa" o "derrota"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func _process(delta: float) -> void:
	pass

# --- FUNCIÓN ÚNICA PARA ABRIR ESTE POPUP DESDE PAUSA O DERROTA ---
func abrir_desde(nodo_origen: CanvasItem, tipo: String) -> void:
	popup_origen = nodo_origen
	tipo_origen = tipo
	
	if tipo == "pausa" and is_instance_valid(popup_origen) and popup_origen.has_method("ocultar_popups_fondo"):
		popup_origen.ocultar_popups_fondo()
		
	show()

func _on_guardar_pressed() -> void:
	print("💾 Guardando progreso y regresando al menú principal...")
	if tipo_origen == "derrota":
		DatosGlobales.enemigo_fijado = false
		
	DatosGlobales.guardar_partida()
	popup_origen = null
	tipo_origen = ""
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu_inicial.tscn")

func _on_no_guardar_pressed() -> void:
	print("🗑️ Borrando partida guardada y restableciendo valores por defecto...")
	if FileAccess.file_exists(DatosGlobales.RUTA_GUARDADO):
		DirAccess.remove_absolute(DatosGlobales.RUTA_GUARDADO)
		
	DatosGlobales.dia_actual = DatosGlobales.DIA_INICIAL
	DatosGlobales.es_fase_noche = false
	DatosGlobales.combate_terminado = false
	DatosGlobales.comida_actual = DatosGlobales.COMIDA_INICIAL
	DatosGlobales.monedas_actuales = DatosGlobales.MONEDAS_INICIALES
	DatosGlobales.vida_max_casa = DatosGlobales.VIDA_MAX_CASA_INICIAL
	DatosGlobales.vida_actual_casa = DatosGlobales.VIDA_ACTUAL_CASA_INICIAL
	
	DatosGlobales.enemigo_fijado = false
	DatosGlobales.tipo_seleccion_elegida = ""
	DatosGlobales.indice_facil_elegido = 1
	DatosGlobales.indice_dificil_elegido = 1
	DatosGlobales.tipo_elemental_elegido = "roca"
	DatosGlobales.id_facil_fijado = 1
	DatosGlobales.id_dificil_fijado = 1
	DatosGlobales.tipo_facil_fijado = "roca"
	DatosGlobales.tipo_dificil_fijado = "roca"
	DatosGlobales.tipo_elemental_fijado = "roca"
	DatosGlobales.tipo_seleccion_fijada = ""
	
	for p in DatosGlobales.mejoras_personajes.keys():
		DatosGlobales.mejoras_personajes[p]["vida_lvl"] = 0
		DatosGlobales.mejoras_personajes[p]["ataque_lvl"] = 0
		DatosGlobales.mejoras_personajes[p]["defensa_lvl"] = 0
		
	popup_origen = null
	tipo_origen = ""
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu_inicial.tscn")

func _on_regresar_pressed() -> void:
	var destino = popup_origen
	var tipo = tipo_origen
	
	# Limpiamos antes de salir para que nunca quede un estado viejo
	popup_origen = null
	tipo_origen = ""
	hide()
	
	if is_instance_valid(destino):
		destino.show()
	elif tipo == "derrota":
		var derrota = get_node_or_null("../PopupDerrota")
		if derrota: derrota.show()
	elif tipo == "pausa":
		var pausa = get_node_or_null("../Pausa")
		if not pausa: pausa = get_node_or_null("../PopupPausa")
		if pausa: pausa.show()

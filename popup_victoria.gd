extends TextureRect

@onready var label_porcentaje_casa: Label = $VidaCasa/porcentajecasa
@onready var label_porcentaje_moustro: Label = $VidaMoustro/porcentajemoutro
@onready var label_monedas_casa: Label = $VidaCasa/monedascasa
@onready var label_monedas_moustro: Label = $VidaMoustro/monedasmoustro
@onready var label_total_monedas: Label = $Total/monedastotales

var monedas_ganadas_total: int = 0

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	if visible:
		calcular_y_mostrar_estadisticas()

func _on_visibility_changed() -> void:
	if visible:
		calcular_y_mostrar_estadisticas()

func calcular_y_mostrar_estadisticas() -> void:
	# --- 1. CASA: Porcentaje de DAÑO RECIBIDO ---
	var vida_perdida_casa = DatosGlobales.vida_max_casa - DatosGlobales.vida_actual_casa
	var porcentaje_daño_casa = clamp((vida_perdida_casa / DatosGlobales.vida_max_casa) * 100.0, 0.0, 100.0)
	
	if label_porcentaje_casa:
		label_porcentaje_casa.text = str(round(porcentaje_daño_casa)) + "%"
		
	if has_node("VidaCasa") and get_node("VidaCasa") is ProgressBar:
		get_node("VidaCasa").value = porcentaje_daño_casa

	# --- 2. MONSTRUO: Porcentaje de DAÑO HECHO ---
	var combate_node = get_parent()
	var stats_enemigo = DatosGlobales.obtener_stats_enemigo_actual()
	var vida_max_m: float = stats_enemigo.get("vida", 100.0)
	var vida_actual_m: float = vida_max_m
	
	if combate_node and "moustro" in combate_node and is_instance_valid(combate_node.moustro):
		var m = combate_node.moustro
		if "vida_max" in m and m.vida_max > 0:
			vida_max_m = m.vida_max
		elif "vida_maxima" in m and m.vida_maxima > 0:
			vida_max_m = m.vida_maxima
			
		if "vida_actual" in m:
			vida_actual_m = clamp(m.vida_actual, 0.0, vida_max_m)
			
	var daño_hecho_moustro = vida_max_m - vida_actual_m
	var porcentaje_daño_moustro = clamp((daño_hecho_moustro / vida_max_m) * 100.0, 0.0, 100.0)
	
	if label_porcentaje_moustro:
		label_porcentaje_moustro.text = str(round(porcentaje_daño_moustro)) + "%"
		
	if has_node("VidaMoustro") and get_node("VidaMoustro") is ProgressBar:
		get_node("VidaMoustro").value = porcentaje_daño_moustro

	# --- 3. Monedas del Monstruo (Basadas en el porcentaje de daño realizado) ---
	var recompensa_base = 100
	var dia = DatosGlobales.dia_actual
	var es_dificil = (DatosGlobales.tipo_seleccion_elegida == "dificil") or (dia == 5 or dia == 10 or dia == 1)
	
	if DatosGlobales.TABLA_ENEMIGOS_DIAS.has(dia):
		if es_dificil:
			recompensa_base = DatosGlobales.TABLA_ENEMIGOS_DIAS[dia]["recompensa_dificil"]
		else:
			recompensa_base = DatosGlobales.TABLA_ENEMIGOS_DIAS[dia]["recompensa_facil"]
			
	var fraccion_daño_m = clamp(daño_hecho_moustro / vida_max_m, 0.0, 1.0)
	var monedas_monstruo = round(recompensa_base * fraccion_daño_m)
	
	if label_monedas_moustro:
		label_monedas_moustro.text = str(int(monedas_monstruo))
		
	# --- 4. Monedas de la Casa (Bono proporcional a la vida restante de la casa) ---
	var fraccion_vida_casa = clamp(DatosGlobales.vida_actual_casa / DatosGlobales.vida_max_casa, 0.0, 1.0)
	var bono_casa = (recompensa_base * 0.5) * fraccion_vida_casa
		
	var monedas_casa_final = round(bono_casa)
	if label_monedas_casa:
		label_monedas_casa.text = str(int(monedas_casa_final))
		
	# --- 5. Total de Monedas ---
	monedas_ganadas_total = int(monedas_monstruo + monedas_casa_final)
	if label_total_monedas:
		label_total_monedas.text = str(monedas_ganadas_total)
		
	print("💰 Recompensas calculadas - Monstruo: ", monedas_monstruo, " | Bono Casa: ", monedas_casa_final, " | Total: ", monedas_ganadas_total)

func _process(delta: float) -> void:
	pass

func _on_continuar_pressed() -> void:
	print("🌙 Sumando monedas al total y avanzando a la fase de noche...")
	
	DatosGlobales.monedas_actuales += monedas_ganadas_total
	DatosGlobales.es_fase_noche = true
	DatosGlobales.enemigo_fijado = false
	DatosGlobales.combate_terminado = false
	DatosGlobales.guardar_partida()
	
	var combate_nodo = get_parent()
	if combate_nodo and combate_nodo.has_method("cambiar_a_escena_noche_precargada"):
		combate_nodo.cambiar_a_escena_noche_precargada()
	elif get_tree():
		get_tree().change_scene_to_file("res://noche.tscn")

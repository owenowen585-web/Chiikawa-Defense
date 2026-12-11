extends TextureRect

func _ready() -> void:
	z_index = 100

func _process(delta: float) -> void:
	pass

# --- BOTÓN: REPETIR BATALLA ---
func _on_reintentar_pressed() -> void:
	print("🔄 Reiniciando batalla manteniendo exactamente el mismo enemigo...")
	
	# Restaura exactamente la vida con la que inició la casa al empezar este día
	if DatosGlobales.vida_casa_inicio_combate > 0.0:
		DatosGlobales.vida_actual_casa = DatosGlobales.vida_casa_inicio_combate
	else:
		DatosGlobales.vida_actual_casa = DatosGlobales.vida_max_casa
		
	print("🛡️ Vida de la casa restaurada a: ", DatosGlobales.vida_actual_casa)
	
	DatosGlobales.guardar_partida()
	
	if get_tree():
		get_tree().reload_current_scene()

# --- BOTÓN: ABRIR POPUP GUARDAR DATOS ---
func _on_menu_pressed() -> void:
	hide()
	var popup_guardar = get_node_or_null("../GuardarDatos")
	if popup_guardar and popup_guardar.has_method("abrir_desde"):
		popup_guardar.abrir_desde(self, "derrota")

extends TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_salir_pressed() -> void:
	hide()
	print("Popup cerrado con éxito.")

func _on_sig_pressed() -> void:
	# --- SUMAMOS UN DÍA Y ACTUALIZAMOS EL ESTADO DE NOCHE / COMBATE ---
	DatosGlobales.dia_actual += 1
	DatosGlobales.es_fase_noche = false
	DatosGlobales.combate_terminado = false
	DatosGlobales.enemigo_fijado = false
	
	# Guardamos inmediatamente en el archivo para que persista el nuevo día
	DatosGlobales.guardar_partida()
	print("📅 ¡Avanzando al Día: ", DatosGlobales.dia_actual, " y guardado en archivo!")
	
	# Cambia a la escena de combate
	var cambio = get_tree().change_scene_to_file("res://combate.tscn")
	if cambio != OK:
		print("¡ERROR: No se pudo cambiar a la escena de combate!")

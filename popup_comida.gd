extends TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_salir_pressed() -> void:
	# Oculta todo el popup de venta de comida
	hide()
	print("¡Popup de comida cerrado con éxito!")

# --- BOTÓN 1: 30 Monedas = 30 de Comida ---
func _on_btn_1_pressed() -> void:
	var costo: int = 50
	var comida_otorgada: int = 50
	
	if DatosGlobales.monedas_actuales >= costo:
		DatosGlobales.monedas_actuales -= costo
		DatosGlobales.comida_actual += comida_otorgada
		
		# --- GUARDADO EN TIEMPO REAL ---
		DatosGlobales.guardar_partida()
		
		print("¡Compra exitosa! Comida actual: ", DatosGlobales.comida_actual, " | Monedas restantes: ", DatosGlobales.monedas_actuales)
	else:
		print("¡No tienes suficientes monedas para el paquete de 30!")

# --- BOTÓN 2: 60 Monedas = 60 de Comida ---
func _on_btn_2_pressed() -> void:
	var costo: int = 100
	var comida_otorgada: int = 100
	
	if DatosGlobales.monedas_actuales >= costo:
		DatosGlobales.monedas_actuales -= costo
		DatosGlobales.comida_actual += comida_otorgada
		
		# --- GUARDADO EN TIEMPO REAL ---
		DatosGlobales.guardar_partida()
		
		print("¡Compra exitosa! Comida actual: ", DatosGlobales.comida_actual, " | Monedas restantes: ", DatosGlobales.monedas_actuales)
	else:
		print("¡No tienes suficientes monedas para el paquete de 60!")

# --- BOTÓN 3: 120 Monedas = 120 de Comida ---
func _on_btn_3_pressed() -> void:
	var costo: int = 150
	var comida_otorgada: int = 150
	
	if DatosGlobales.monedas_actuales >= costo:
		DatosGlobales.monedas_actuales -= costo
		DatosGlobales.comida_actual += comida_otorgada
		
		# --- GUARDADO EN TIEMPO REAL ---
		DatosGlobales.guardar_partida()
		
		print("¡Compra exitosa! Comida actual: ", DatosGlobales.comida_actual, " | Monedas restantes: ", DatosGlobales.monedas_actuales)
	else:
		print("¡No tienes suficientes monedas para el paquete de 120!")

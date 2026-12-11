extends TextureRect

# --- REFERENCIAS A NODOS ---
@onready var progress_bar: ProgressBar = $Casa/ProgressBar

# Costo por cada 100 de vida recuperada
const COSTO_POR_BLOQUE: int = 10
const VIDA_POR_BLOQUE: float = 100.0

func _ready() -> void:
	actualizar_barra_vida()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if visible:
			actualizar_barra_vida()

func actualizar_barra_vida() -> void:
	if progress_bar:
		# IMPORTANTE: Forzamos los valores explícitamente para que la barra pinte el porcentaje real
		progress_bar.min_value = 0.0
		progress_bar.max_value = DatosGlobales.vida_max_casa
		progress_bar.value = DatosGlobales.vida_actual_casa
		print("Barra actualizada -> Vida actual: ", DatosGlobales.vida_actual_casa, " / Máxima: ", DatosGlobales.vida_max_casa)

func _on_salir_pressed() -> void:
	hide()
	print("¡Popup cerrado con éxito!")

# --- BOTÓN IZQUIERDO: Curar de 100 en 100 por 30 monedas ---
func _on_mejora_1_pressed() -> void:
	if DatosGlobales.vida_actual_casa >= DatosGlobales.vida_max_casa:
		print("¡La casa ya está reparada al 100%!")
		return
		
	if DatosGlobales.monedas_actuales >= COSTO_POR_BLOQUE:
		DatosGlobales.monedas_actuales -= COSTO_POR_BLOQUE
		DatosGlobales.vida_actual_casa = min(DatosGlobales.vida_actual_casa + VIDA_POR_BLOQUE, DatosGlobales.vida_max_casa)
		
		# --- GUARDADO EN TIEMPO REAL ---
		DatosGlobales.guardar_partida()
		
		actualizar_barra_vida()
		print("¡Casa reparada en 100! Vida actual: ", DatosGlobales.vida_actual_casa)
	else:
		print("¡No tienes suficientes monedas! Cuesta 30 monedas.")

# --- BOTÓN DERECHO: Usar todas las monedas posibles hasta llenar la vida ---
func _on_mejora_total_pressed() -> void:
	if DatosGlobales.vida_actual_casa >= DatosGlobales.vida_max_casa:
		print("¡La casa ya está reparada al 100%!")
		return
		
	if DatosGlobales.monedas_actuales <= 0:
		print("¡No tienes monedas disponibles!")
		return
		
	var vida_faltante = DatosGlobales.vida_max_casa - DatosGlobales.vida_actual_casa
	var bloques_necesarios = ceil(vida_faltante / VIDA_POR_BLOQUE)
	var bloques_que_puedo_comprar = floor(DatosGlobales.monedas_actuales / COSTO_POR_BLOQUE)
	var bloques_a_curar = min(bloques_necesarios, bloques_que_puedo_comprar)
	
	if bloques_a_curar > 0:
		var costo_total = int(bloques_a_curar) * COSTO_POR_BLOQUE
		var vida_a_recuperar = bloques_a_curar * VIDA_POR_BLOQUE
		
		DatosGlobales.monedas_actuales -= costo_total
		DatosGlobales.vida_actual_casa = min(DatosGlobales.vida_actual_casa + vida_a_recuperar, DatosGlobales.vida_max_casa)
		
		# --- GUARDADO EN TIEMPO REAL ---
		DatosGlobales.guardar_partida()
		
		actualizar_barra_vida()
		print("¡Reparación masiva exitosa! Se usaron ", costo_total, " monedas.")
	else:
		print("¡No tienes suficientes monedas para completar ni siquiera un bloque!")

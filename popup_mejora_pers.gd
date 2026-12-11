extends TextureRect

# --- REFERENCIAS A LAS SECCIONES PRINCIPALES ---
@onready var nodo_inicio: Control = $inicio
@onready var nodo_mejoras: Control = $mejoras

# --- REFERENCIAS DENTRO DE MEJORAS ---
@onready var label_nombre: Label = $mejoras/Nombre
@onready var label_comida_num: Label = $mejoras/Comida/comidaNum
@onready var img_personaje: TextureRect = $mejoras/personaje

# --- ICONOS DE TIPO ---
@onready var icono_papel: TextureRect = $mejoras/Papel
@onready var icono_roca: TextureRect = $mejoras/Roca
@onready var icono_tijeras: TextureRect = $mejoras/Tijeras

# --- BARRAS DE PROGRESO DE MEJORAS (De 0 a 5 Niveles) ---
@onready var barra_vida: ProgressBar = $mejoras/Vida
@onready var barra_ataque: ProgressBar = $mejoras/Ataque
@onready var barra_defensa: ProgressBar = $mejoras/Defensa

# --- ETIQUETAS DE COSTOS DE MONEDAS EN LA INTERFAZ ---
@onready var label_costo_vida: Label = $"mejoras/Vida/cantidadvida"
@onready var label_costo_ataque: Label = $"mejoras/Ataque/cantidaddaño"
@onready var label_costo_defensa: Label = $"mejoras/Defensa/cantidaddef"

# --- VARIABLE PARA SABER QUÉ PERSONAJE ESTÁ SELECCIONADO ACTUALMENTE ---
var personaje_seleccionado: String = ""

func _ready() -> void:
	if nodo_inicio: nodo_inicio.show()
	if nodo_mejoras: nodo_mejoras.hide()

func _process(delta: float) -> void:
	pass

# --- FUNCIÓN AUXILIAR PARA MOSTRAR LA VISTA DE MEJORAS ---
func abrir_mejora(nombre_amigable: String, clave_interna: String, costo: String, ruta_imagen: String, tipo_icono: String) -> void:
	personaje_seleccionado = clave_interna
	
	if nodo_inicio: nodo_inicio.hide()
	if nodo_mejoras: nodo_mejoras.show()
	
	if label_nombre: label_nombre.text = nombre_amigable
	if label_comida_num: label_comida_num.text = costo
	
	if img_personaje:
		var textura = load(ruta_imagen)
		if textura: img_personaje.texture = textura
			
	if icono_papel: icono_papel.hide()
	if icono_roca: icono_roca.hide()
	if icono_tijeras: icono_tijeras.hide()
	
	if tipo_icono == "papel" and icono_papel: icono_papel.show()
	elif tipo_icono == "roca" and icono_roca: icono_roca.show()
	elif tipo_icono == "tijeras" and icono_tijeras: icono_tijeras.show()
		
	actualizar_barras_visuales()
	actualizar_etiquetas_costos()

func obtener_costo_mejora(nivel_actual: int) -> int:
	match nivel_actual:
		0: return 20
		1: return 40
		2: return 60
		3: return 80
		4: return 100
		_: return 0

func actualizar_barras_visuales() -> void:
	if not DatosGlobales.mejoras_personajes.has(personaje_seleccionado): return
	var niveles = DatosGlobales.mejoras_personajes[personaje_seleccionado]
	
	for barra in [barra_vida, barra_ataque, barra_defensa]:
		if barra:
			barra.min_value = 0.0
			barra.max_value = 5.0
			barra.step = 1.0
			
	if barra_vida: barra_vida.value = niveles["vida_lvl"]
	if barra_ataque: barra_ataque.value = niveles["ataque_lvl"]
	if barra_defensa: barra_defensa.value = niveles["defensa_lvl"]

func actualizar_etiquetas_costos() -> void:
	if not DatosGlobales.mejoras_personajes.has(personaje_seleccionado): return
	var niveles = DatosGlobales.mejoras_personajes[personaje_seleccionado]
	
	if label_costo_vida:
		var lvl_v = niveles["vida_lvl"]
		label_costo_vida.text = "MAX" if lvl_v >= 5 else str(obtener_costo_mejora(lvl_v))
			
	if label_costo_ataque:
		var lvl_a = niveles["ataque_lvl"]
		label_costo_ataque.text = "MAX" if lvl_a >= 5 else str(obtener_costo_mejora(lvl_a))
			
	if label_costo_defensa:
		var lvl_d = niveles["defensa_lvl"]
		label_costo_defensa.text = "MAX" if lvl_d >= 5 else str(obtener_costo_mejora(lvl_d))

func imprimir_estado_actual(accion: String) -> void:
	var vida_val = DatosGlobales.obtener_stat_actual(personaje_seleccionado, "vida")
	var ataque_val = DatosGlobales.obtener_stat_actual(personaje_seleccionado, "ataque")
	var defensa_val = DatosGlobales.obtener_stat_actual(personaje_seleccionado, "defensa")
	print(" [", accion, "] Monedas restantes: ", DatosGlobales.monedas_actuales)

# --- BOTONES DE PERSONAJES ---
func _on_chiikawa_pressed() -> void: abrir_mejora("Chiikawa", "chiikawa", "30", "res://Assets/Noche/chiikawa.png", "papel")
func _on_kujumaju_pressed() -> void: abrir_mejora("Kurimanju", "kurimanju", "90", "res://Assets/Noche/kuju.png", "papel")
func _on_usagi_pressed() -> void: abrir_mejora("Usagi", "usagi", "60", "res://Assets/Noche/usagi.png", "roca")
func _on_momonga_pressed() -> void: abrir_mejora("Momonga", "momonga", "105", "res://Assets/Noche/momonga.png", "roca")
func _on_hachiware_pressed() -> void: abrir_mejora("Hachiware", "hachiware", "45", "res://Assets/Noche/Hachiware.png", "tijeras")
func _on_rakko_pressed() -> void: abrir_mejora("Rakko", "rakko", "120", "res://Assets/Noche/rakko.png", "tijeras")

# --- BOTONES DE CONTROL GENERALES ---
func _on_regresar_pressed() -> void:
	if nodo_mejoras and nodo_mejoras.visible:
		nodo_mejoras.hide()
		nodo_inicio.show()

func _on_salir_pressed() -> void:
	hide()

# --- BOTONES DE MEJORA ---
func _on_btn_salud_pressed() -> void:
	if personaje_seleccionado == "": return
	var datos_pers = DatosGlobales.mejoras_personajes[personaje_seleccionado]
	
	if datos_pers["vida_lvl"] < 5:
		var costo_actual = obtener_costo_mejora(datos_pers["vida_lvl"])
		if DatosGlobales.monedas_actuales >= costo_actual:
			DatosGlobales.monedas_actuales -= costo_actual
			datos_pers["vida_lvl"] += 1
			
			# --- GUARDADO EN TIEMPO REAL ---
			DatosGlobales.guardar_partida()
			
			actualizar_barras_visuales()
			actualizar_etiquetas_costos()
			imprimir_estado_actual("MEJORA DE SALUD")

func _on_btn_daño_pressed() -> void:
	if personaje_seleccionado == "": return
	var datos_pers = DatosGlobales.mejoras_personajes[personaje_seleccionado]
	
	if datos_pers["ataque_lvl"] < 5:
		var costo_actual = obtener_costo_mejora(datos_pers["ataque_lvl"])
		if DatosGlobales.monedas_actuales >= costo_actual:
			DatosGlobales.monedas_actuales -= costo_actual
			datos_pers["ataque_lvl"] += 1
			
			# --- GUARDADO EN TIEMPO REAL ---
			DatosGlobales.guardar_partida()
			
			actualizar_barras_visuales()
			actualizar_etiquetas_costos()
			imprimir_estado_actual("MEJORA DE DAÑO")

func _on_btn_defensa_pressed() -> void:
	if personaje_seleccionado == "": return
	var datos_pers = DatosGlobales.mejoras_personajes[personaje_seleccionado]
	
	if datos_pers["defensa_lvl"] < 5:
		var costo_actual = obtener_costo_mejora(datos_pers["defensa_lvl"])
		if DatosGlobales.monedas_actuales >= costo_actual:
			DatosGlobales.monedas_actuales -= costo_actual
			datos_pers["defensa_lvl"] += 1
			
			# --- GUARDADO EN TIEMPO REAL ---
			DatosGlobales.guardar_partida()
			
			actualizar_barras_visuales()
			actualizar_etiquetas_costos()
			imprimir_estado_actual("MEJORA DE DEFENSA")

extends Node2D

# --- REFERENCIAS A NODOS EN LA ESCENA ---
@onready var label_monedas: Label = $tablero/Monedas
@onready var label_comida: Label = $tablero/Comida
@onready var label_dia: Label = $tablero/Dia

var popups_noche: Array[CanvasItem] = []

func _ready() -> void:
	# Quitamos la lectura del archivo .save aquí. 
	# Únicamente reseteamos la comida de combate a 0 en memoria para la fase nocturna.
	DatosGlobales.comida_actual = 0
	actualizar_interfaz_noche()
	registrar_popups_noche()
	
	var popup_tuto = obtener_popup_tuto_noche()
	if popup_tuto:
		if DatosGlobales.dia_actual == 1:
			popup_tuto.show()
		else:
			popup_tuto.hide()
			
	actualizar_bloqueo_botones()

func obtener_popup_tuto_noche() -> Control:
	for nombre in ["TutoNoche", "TutorialNoche", "PopupTutoNoche", "Tuto", "Tutorial"]:
		var nodo = get_node_or_null(nombre)
		if nodo and nodo is Control:
			return nodo
	for hijo in popups_noche:
		if hijo is Control and hijo.has_method("_on_continuar_pressed"):
			return hijo
	return null

func _process(delta: float) -> void:
	actualizar_interfaz_noche()

func actualizar_interfaz_noche() -> void:
	if label_monedas:
		label_monedas.text = str(DatosGlobales.monedas_actuales)
		
	if label_comida:
		label_comida.text = str(DatosGlobales.comida_actual) 
		
	if label_dia:
		label_dia.text = "Noche: " + str(DatosGlobales.dia_actual)

func comprar_comida(cantidad_comida: int, costo_monedas: int) -> void:
	if DatosGlobales.monedas_actuales >= costo_monedas:
		DatosGlobales.monedas_actuales -= costo_monedas
		DatosGlobales.comida_actual += cantidad_comida
		
		actualizar_interfaz_noche()
		print("¡Comida comprada con éxito! Comida actual:", DatosGlobales.comida_actual)
	else:
		print("¡No tienes suficientes monedas para comprar comida!")

# --- CONTROL DE POPUPS Y BLOQUEO DE BOTONES ---
func registrar_popups_noche() -> void:
	popups_noche.clear()
	for hijo in get_children():
		if es_popup_noche(hijo):
			popups_noche.append(hijo)
			if not hijo.visibility_changed.is_connected(_on_popup_visibility_changed):
				hijo.visibility_changed.connect(_on_popup_visibility_changed.bind(hijo))

func es_popup_noche(nodo: Node) -> bool:
	if not (nodo is CanvasItem):
		return false
	if nodo.name == "GuardarDatos" or nodo.has_method("restaurar_popups_fondo") or "pausa" in nodo.name.to_lower():
		return false
	var nombre = nodo.name.to_lower()
	if "popup" in nombre or "tuto" in nombre:
		return true
	if nodo.has_method("_on_salir_pressed") or nodo.has_method("actualizar_barra_vida") or nodo.has_method("abrir_mejora") or nodo.has_method("_on_sig_pressed") or nodo.has_method("_on_btn_1_pressed") or nodo.has_method("_on_continuar_pressed"):
		return true
	return false

func _on_popup_visibility_changed(popup_cambiado: CanvasItem) -> void:
	if popup_cambiado.visible:
		for otro in popups_noche:
			if otro != popup_cambiado and otro.visible:
				otro.hide()
	actualizar_bloqueo_botones()

func actualizar_bloqueo_botones() -> void:
	var hay_popup_abierto: bool = false
	for popup in popups_noche:
		if is_instance_valid(popup) and popup.visible:
			hay_popup_abierto = true
			break
	_actualizar_botones_recursivo(self, hay_popup_abierto)

func _actualizar_botones_recursivo(nodo: Node, bloqueado: bool) -> void:
	var tuto = obtener_popup_tuto_noche()
	var tuto_activo = (is_instance_valid(tuto) and tuto.visible)
	
	for hijo in nodo.get_children():
		if hijo in popups_noche or hijo.name == "GuardarDatos" or hijo.has_method("restaurar_popups_fondo"):
			continue
		if hijo is BaseButton:
			var nombre_hijo = hijo.name.to_lower()
			var nombre_padre = hijo.get_parent().name.to_lower() if hijo.get_parent() else ""
			if "pausa" in nombre_hijo or "pause" in nombre_hijo or "pausa" in nombre_padre or "pause" in nombre_padre:
				hijo.disabled = tuto_activo
				continue
			hijo.disabled = bloqueado
		_actualizar_botones_recursivo(hijo, bloqueado)

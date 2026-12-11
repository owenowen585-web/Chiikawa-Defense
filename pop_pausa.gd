extends TextureRect

var popups_ocultos: Array[CanvasItem] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visibility_changed.connect(_on_visibility_changed)
	if visible:
		ocultar_popups_fondo()

func _process(delta: float) -> void:
	pass

func _on_visibility_changed() -> void:
	if visible:
		ocultar_popups_fondo()

func ocultar_popups_fondo() -> void:
	var padre = get_parent()
	if not padre:
		return
		
	for hijo in padre.get_children():
		if hijo == self:
			continue
		if hijo.name == "GuardarDatos" or hijo.name == "Musica" or hijo.has_method("restaurar_popups_fondo"):
			continue
		if hijo is CanvasItem and hijo.visible:
			var nombre_bajo = hijo.name.to_lower()
			if "popup" in nombre_bajo or nombre_bajo in ["configuracion", "tienda", "mejoras", "eleccion", "victoria", "derrota"]:
				hijo.hide()
				if not popups_ocultos.has(hijo):
					popups_ocultos.append(hijo)

func restaurar_popups_fondo() -> void:
	for popup in popups_ocultos:
		if is_instance_valid(popup):
			popup.show()
	popups_ocultos.clear()

func _on_reanudar_pressed() -> void:
	restaurar_popups_fondo()
	get_tree().paused = false
	hide()

func _on_continuar_pressed() -> void:
	_on_reanudar_pressed()

func _on_configuracion_pressed() -> void:
	var popup_musica = _obtener_popup_musica()
	if popup_musica:
		hide()
		if popup_musica.has_method("abrir_desde"):
			popup_musica.abrir_desde(self, "pausa")
		else:
			popup_musica.show()
	else:
		print("⚠️ No se encontró el popup Musica desde Pausa")

func _obtener_popup_musica() -> CanvasItem:
	var nodo = get_node_or_null("../Musica")
	if nodo and nodo is CanvasItem:
		return nodo
	nodo = get_node_or_null("Musica")
	if nodo and nodo is CanvasItem:
		return nodo
	var padre = get_parent()
	if padre:
		var buscado = padre.find_child("Musica", true, false)
		if buscado and buscado is CanvasItem:
			return buscado
	return null

func _on_menu_pressed() -> void:
	ocultar_popups_fondo()
	hide()
	var popup_guardar = get_node_or_null("../GuardarDatos")
	if popup_guardar and popup_guardar.has_method("abrir_desde"):
		popup_guardar.abrir_desde(self, "pausa")

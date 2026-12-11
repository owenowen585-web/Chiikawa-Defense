extends TextureRect

func _ready() -> void:
	z_index = 120
	visibility_changed.connect(_on_visibilidad_cambiada)
	_actualizar_boton_pausa()

func _process(delta: float) -> void:
	pass

func _on_visibilidad_cambiada() -> void:
	_actualizar_boton_pausa()

func _actualizar_boton_pausa() -> void:
	var escena = get_parent()
	if not escena:
		return
	_cambiar_estado_pausa_recursivo(escena, visible)

func _cambiar_estado_pausa_recursivo(nodo: Node, bloqueado: bool) -> void:
	for hijo in nodo.get_children():
		if hijo == self:
			continue
		if hijo is BaseButton:
			var n = hijo.name.to_lower()
			var p = hijo.get_parent().name.to_lower() if hijo.get_parent() else ""
			if "pausa" in n or "pause" in n or "pausa" in p or "pause" in p:
				hijo.disabled = bloqueado
		_cambiar_estado_pausa_recursivo(hijo, bloqueado)

func _on_continuar_pressed() -> void:
	hide()
	var popup_eleccion = get_node_or_null("../PopupEleccion")
	if popup_eleccion:
		popup_eleccion.show()

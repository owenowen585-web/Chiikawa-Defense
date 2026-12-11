extends Node2D

@onready var popup_nuevo_juego: Control = $NuevoJuego
@onready var popup_continuar: Control = $ContinuarPartida
@onready var popup_configuracion: Control = $Musica
@onready var popup_referencias: Control = $Referencias
var popup_no_continuar: Control = null

func _ready() -> void:
	if popup_configuracion == null:
		popup_configuracion = get_node_or_null("Musica")
	if popup_referencias == null:
		popup_referencias = get_node_or_null("Referencias")

	popup_no_continuar = obtener_popup_no_continuar()
	
	for popup in [popup_nuevo_juego, popup_continuar, popup_no_continuar, popup_configuracion, popup_referencias]:
		if popup:
			if not popup.visibility_changed.is_connected(_on_popups_visibility_changed):
				popup.visibility_changed.connect(_on_popups_visibility_changed)
			popup.hide()
			
	bloquear_botones_menu(false)

func _process(delta: float) -> void:
	pass

func obtener_popup_no_continuar() -> Control:
	for nombre in ["NoContinuarPartida", "NoContinuar", "PopupNoContinuar", "SinPartida"]:
		var nodo = get_node_or_null(nombre)
		if nodo and nodo is Control:
			return nodo
			
	for hijo in get_children():
		if hijo is Control and hijo != popup_nuevo_juego and hijo != popup_continuar and hijo != popup_configuracion and hijo != popup_referencias:
			if hijo.has_method("_on_regresar_pressed") and not hijo.has_method("_on_continuar_pressed"):
				return hijo
	return null

func _on_popups_visibility_changed() -> void:
	var algun_popup_abierto = false
	for popup in [popup_nuevo_juego, popup_continuar, popup_no_continuar, popup_configuracion, popup_referencias]:
		if popup and popup.visible:
			algun_popup_abierto = true
			break
	bloquear_botones_menu(algun_popup_abierto)

func bloquear_botones_menu(bloqueado: bool) -> void:
	_actualizar_botones_recursivo(self, bloqueado)

func _actualizar_botones_recursivo(nodo: Node, bloqueado: bool) -> void:
	for hijo in nodo.get_children():
		if hijo == popup_nuevo_juego or hijo == popup_continuar or hijo == popup_no_continuar or hijo == popup_configuracion or hijo == popup_referencias:
			continue
		if hijo is BaseButton:
			hijo.disabled = bloqueado
		_actualizar_botones_recursivo(hijo, bloqueado)

# --- NUEVO JUEGO: Si hay guardado pide confirmación; si no, va al cómic de inicio ---
func _on_nuevo_game_pressed() -> void:
	if FileAccess.file_exists(DatosGlobales.RUTA_GUARDADO):
		if popup_nuevo_juego:
			popup_nuevo_juego.show()
	else:
		print("🎮 No hay partida guardada. Iniciando nueva partida y abriendo cómic...")
		DatosGlobales.iniciar_nueva_partida()
		var cambio = get_tree().change_scene_to_file("res://inicio.tscn")
		if cambio != OK:
			print("¡ERROR: No se pudo cambiar a la escena de inicio!")

# --- CONTINUAR: Si hay guardado muestra resumen; si no, abre el aviso ---
func _on_continuar_pressed() -> void:
	print("📂 Intentando cargar la partida guardada del archivo...")
	
	if DatosGlobales.cargar_partida():
		print("✅ ¡Partida cargada con éxito! Mostrando resumen...")
		if popup_continuar:
			popup_continuar.show()
	else:
		print("⚠️ No hay archivo de guardado previo. Mostrando popup de aviso...")
		if popup_no_continuar:
			popup_no_continuar.show()

func _on_configuracion_pressed() -> void:
	if popup_configuracion:
		popup_configuracion.show()

func _on_salir_pressed() -> void:
	get_tree().quit()

func _on_datos_pressed() -> void:
	if popup_referencias:
		popup_referencias.show()

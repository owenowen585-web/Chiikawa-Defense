extends TextureRect

@onready var label_nombre: CanvasItem = _buscar_nodo_por_nombre(["Nombre", "nombre", "Titulo", "Título"])
@onready var seccion_empresa: CanvasItem = _buscar_nodo_por_nombre(["Empresa", "empresa"])
@onready var seccion_franquicia: CanvasItem = _buscar_nodo_por_nombre(["Franquicia", "franquicia"])
@onready var seccion_herramientas: CanvasItem = _buscar_nodo_por_nombre(["Herramientas", "herramientas"])
@onready var seccion_musica: CanvasItem = _buscar_nodo_por_nombre(["Musica", "Música", "musica", "música"])

@onready var boton_atras: CanvasItem = _buscar_nodo_por_nombre(["Atras", "Atrás", "atras", "atrás"])
@onready var boton_siguiente: CanvasItem = _buscar_nodo_por_nombre(["Siguiente", "siguiente"])
@onready var boton_regresar: CanvasItem = _buscar_nodo_por_nombre(["Regresar", "regresar"])

var _orden_secciones: Array[CanvasItem] = []
var _indice_actual: int = 0

func _ready() -> void:
	_orden_secciones = [
		seccion_empresa,
		seccion_franquicia,
		seccion_herramientas,
		seccion_musica
	]

	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)

	_reiniciar_a_primera_seccion()

func _process(delta: float) -> void:
	pass

func _buscar_nodo_por_nombre(nombres_candidatos: Array[String]) -> CanvasItem:
	for nombre in nombres_candidatos:
		var directo := find_child(nombre, true, false)
		if directo and directo is CanvasItem:
			return directo

	var minusculas_objetivo: Array[String] = []
	for nombre in nombres_candidatos:
		minusculas_objetivo.append(nombre.to_lower())

	for hijo in find_children("*", "", true, false):
		if hijo is CanvasItem and hijo.name.to_lower() in minusculas_objetivo:
			return hijo
	return null

func _on_visibility_changed() -> void:
	if visible:
		_reiniciar_a_primera_seccion()

func _reiniciar_a_primera_seccion() -> void:
	_indice_actual = 0
	if label_nombre:
		label_nombre.visible = false
		label_nombre.hide()
	_actualizar_vista()

func _actualizar_vista() -> void:
	if label_nombre:
		label_nombre.visible = false
		label_nombre.hide()

	var total := _orden_secciones.size()
	if total == 0:
		return

	_indice_actual = clampi(_indice_actual, 0, total - 1)

	for i in range(total):
		var seccion := _orden_secciones[i]
		if seccion:
			seccion.visible = (i == _indice_actual)

	var es_primera := (_indice_actual == 0)
	var es_ultima := (_indice_actual == total - 1)

	if boton_atras:
		boton_atras.visible = not es_primera
	if boton_siguiente:
		boton_siguiente.visible = not es_ultima
	if boton_regresar:
		boton_regresar.visible = true

func _on_atras_pressed() -> void:
	if _indice_actual > 0:
		_indice_actual -= 1
		_actualizar_vista()

func _on_siguiente_pressed() -> void:
	if _indice_actual < _orden_secciones.size() - 1:
		_indice_actual += 1
		_actualizar_vista()

func _on_regresar_pressed() -> void:
	_reiniciar_a_primera_seccion()
	hide()

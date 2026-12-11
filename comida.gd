extends TextureButton

# Apuntamos al nodo correcto que se llama PopupComida
@onready var popup_comida = $"../PopupComida"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass # Lo dejamos vacío para que no se ejecute infinitamente

# Esta función se ejecuta únicamente cuando haces clic en el botón
func _on_pressed() -> void:
	if popup_comida:
		# Si el nodo es de tipo Window, AcceptDialog o Popup, usamos popup() para mostrarlo centrado
		if popup_comida.has_method("popup"):
			popup_comida.popup()
		else:
			popup_comida.show()
		print("¡Popup de Comida abierto con éxito!")
	else:
		print("¡ERROR: No se encontró el nodo 'PopupComida'!")

extends TextureButton

# Referencia al popup usando la ruta relativa que mencionaste
@onready var popup_casa = $"../PopupMejoraPers"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Conectamos la señal pressed por código para mayor seguridad
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if popup_casa:
		# Si el nodo es de tipo Window, AcceptDialog o Popup, usamos popup() para mostrarlo centrado
		if popup_casa.has_method("popup"):
			popup_casa.popup()
		else:
			popup_casa.show()
		print("¡Popup abierto con éxito!")
	else:
		print("¡ERROR: No se encontró el nodo 'popup Casa'!")

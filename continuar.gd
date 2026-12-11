extends TextureButton

@onready var popup_sig_dia = $"../PopupSigDia"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass # Lo dejamos vacío para que no se ejecute cada fotograma

# Esta función se ejecuta únicamente cuando haces clic en el botón
func _on_pressed() -> void:
	if popup_sig_dia:
		if popup_sig_dia.has_method("popup"):
			popup_sig_dia.popup()
		else:
			popup_sig_dia.show()
		print("¡Popup del siguiente día abierto con éxito!")
	else:
		print("¡ERROR: No se encontró el nodo 'PopupSigDia'!")

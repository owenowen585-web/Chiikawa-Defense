extends TextureButton

# Como PopPausa es hermano de BtnPausa, subimos un nivel con ".." para encontrarlo
@onready var pop_pausa: TextureRect = $"../PopPausa"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Asegurarnos de que el menú de pausa inicie oculto al arrancar
	if pop_pausa:
		pop_pausa.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Esta función debe estar conectada a la señal "pressed" de este mismo botón
func _on_pressed() -> void:
	# 1. Pausar el árbol de nodos del juego
	get_tree().paused = true
	
	# 2. Mostrar el menú / popup de pausa
	if pop_pausa:
		pop_pausa.show()

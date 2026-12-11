extends TextureRect

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _on_si_pressed() -> void:
	print("🎮 Creando nueva partida y abriendo cómic de inicio...")
	DatosGlobales.iniciar_nueva_partida()
	
	var cambio = get_tree().change_scene_to_file("res://inicio.tscn")
	if cambio != OK:
		print("¡ERROR: No se pudo cambiar a la escena de inicio!")

func _on_no_pressed() -> void:
	hide()

extends TextureRect

@onready var label_dia: Label = $Dia/diaNum
@onready var label_hora: Label = $Hora/horaNum
@onready var label_comida: Label = $Comida/comidaNum
@onready var label_monedas: Label = $Monedas/monedasNum
@onready var label_estado: Label = $Estado/estadonom

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	if visible:
		actualizar_datos_guardados()

func _process(delta: float) -> void:
	pass

func _on_visibility_changed() -> void:
	if visible:
		actualizar_datos_guardados()

func actualizar_datos_guardados() -> void:
	if label_dia:
		label_dia.text = str(DatosGlobales.dia_actual)
		
	if label_hora:
		label_hora.text = "Noche" if DatosGlobales.es_fase_noche else "Día"
		
	if label_comida:
		label_comida.text = str(DatosGlobales.comida_actual)
		
	if label_monedas:
		label_monedas.text = str(DatosGlobales.monedas_actuales)
		
	if label_estado:
		if DatosGlobales.es_fase_noche:
			label_estado.text = "Descanzo"
		elif DatosGlobales.combate_terminado:
			label_estado.text = "Victoria"
		else:
			label_estado.text = "Combate"

func _on_continuar_pressed() -> void:
	print("▶️ Continuando partida guardada...")
	DatosGlobales.cargar_partida()
	
	if DatosGlobales.es_fase_noche:
		get_tree().change_scene_to_file("res://noche.tscn")
	else:
		get_tree().change_scene_to_file("res://combate.tscn")

func _on_regresar_pressed() -> void:
	hide()

extends TextureRect

# --- RUTAS DE LOS ENEMIGOS ---
const FACILES = [
	"res://Assets/Combate/Moustro1S.png",
	"res://Assets/Combate/Moustro2S.png",
	"res://Assets/Combate/Moustro3S.png",
	"res://Assets/Combate/Moustro4S.png",
	"res://Assets/Combate/Moustro5S.png",
	"res://Assets/Combate/Moustro6S.png",
	"res://Assets/Combate/Moustro7S.png",
	"res://Assets/Combate/Moustro8S.png",
	"res://Assets/Combate/Mosutro9S.png"
]

const DIFICILES = [
	"res://Assets/Combate/ChikabuS.png",
	"res://Assets/Combate/ElefanteS.png",
	"res://Assets/Combate/MascaraS.png",
	"res://Assets/Combate/Quimera1S.png"
]

const TIPOS_POSIBLES = ["papel", "roca", "tijeras"]

var tipo_sel: String = ""
var indice_f: int = 1
var indice_d: int = 1
var tipo_elem: String = "roca"

@onready var boton_facil: TextureButton = $Facil
@onready var boton_dificil: TextureButton = $Dificil
@onready var boton_especial: TextureButton = $Especial

@onready var label_recompensa_f: Label = $Facil/recompensaf
@onready var label_recompensa_d: Label = $Dificil/recompensad
@onready var label_recompensa_esp: Label = $Especial/recompensaesp

func _ready() -> void:
	randomize()
	configurar_popup_segun_dia()

func configurar_popup_segun_dia() -> void:
	var dia = DatosGlobales.dia_actual
	print("📅 Configurando popup de elección para el Día: ", dia)
	
	ocultar_y_desactivar(boton_facil)
	ocultar_y_desactivar(boton_dificil)
	ocultar_y_desactivar(boton_especial)
	
	var stats_dia = DatosGlobales.TABLA_ENEMIGOS_DIAS.get(dia, {"recompensa_facil": 100, "recompensa_dificil": 100})
	var recompensa_f = stats_dia["recompensa_facil"]
	var recompensa_d = stats_dia["recompensa_dificil"]
	
	# --- SI YA HAY UN ENEMIGO FIJADO (POR REINTENTO O CARGA DE PARTIDA) ---
	if DatosGlobales.enemigo_fijado:
		print("🔄 Cargando exactamente los monstruos y tipos guardados previamente...")
		
		if dia == 5:
			mostrar_y_activar(boton_especial)
			configurar_boton(boton_especial, "res://Assets/Combate/DekatsuyoS.png", DatosGlobales.tipo_elemental_fijado)
			if label_recompensa_esp: label_recompensa_esp.text = " +" + str(recompensa_d)
		elif dia == 10:
			mostrar_y_activar(boton_especial)
			configurar_boton(boton_especial, "res://Assets/Combate/anokoS.png", DatosGlobales.tipo_elemental_fijado)
			if label_recompensa_esp: label_recompensa_esp.text = "¡FIN!"
		else:
			if dia == 1:
				mostrar_y_activar(boton_especial)
				var idx_f = DatosGlobales.id_facil_fijado - 1
				var sprite = FACILES[clamp(idx_f, 0, FACILES.size() - 1)]
				configurar_boton(boton_especial, sprite, DatosGlobales.tipo_elemental_fijado)
				if label_recompensa_esp: label_recompensa_esp.text = "+" + str(recompensa_d)
			else:
				mostrar_y_activar(boton_facil)
				mostrar_y_activar(boton_dificil)
				
				# 1. Cargamos el monstruo fácil exacto y su tipo independiente guardado
				var idx_f = DatosGlobales.id_facil_fijado - 1
				var sprite_f = FACILES[clamp(idx_f, 0, FACILES.size() - 1)]
				configurar_boton(boton_facil, sprite_f, DatosGlobales.tipo_facil_fijado)
				if label_recompensa_f: label_recompensa_f.text = " +" + str(recompensa_f)
				
				# 2. Cargamos el monstruo difícil exacto y su tipo independiente guardado
				var idx_d = DatosGlobales.id_dificil_fijado - 1
				var sprite_d = DIFICILES[clamp(idx_d, 0, DIFICILES.size() - 1)]
				configurar_boton(boton_dificil, sprite_d, DatosGlobales.tipo_dificil_fijado)
				if label_recompensa_d: label_recompensa_d.text = " +" + str(recompensa_d)
		return

	# --- SI ES NUEVO PARA ESTE DÍA, GENERAMOS Y GUARDAMOS DE INMEDIATO ---
	if dia == 1:
		mostrar_y_activar(boton_especial)
		var index_aleatorio = randi() % FACILES.size()
		var sprite_elegido = FACILES[index_aleatorio]
		tipo_elem = TIPOS_POSIBLES.pick_random()
		indice_f = index_aleatorio + 1
		
		configurar_boton(boton_especial, sprite_elegido, tipo_elem)
		
		DatosGlobales.enemigo_fijado = true
		DatosGlobales.id_facil_fijado = indice_f
		DatosGlobales.tipo_elemental_fijado = tipo_elem
		DatosGlobales.guardar_partida()
		
		if label_recompensa_esp:
			label_recompensa_esp.text = "+" + str(recompensa_d)
			
	elif dia == 5:
		mostrar_y_activar(boton_especial)
		var sprite_jefe = "res://Assets/Combate/DekatsuyoS.png"
		tipo_elem = TIPOS_POSIBLES.pick_random()
		
		configurar_boton(boton_especial, sprite_jefe, tipo_elem)
		
		DatosGlobales.enemigo_fijado = true
		DatosGlobales.tipo_elemental_fijado = tipo_elem
		DatosGlobales.guardar_partida()
		
		if label_recompensa_esp:
			label_recompensa_esp.text = " +" + str(recompensa_d)
			
	elif dia == 10:
		mostrar_y_activar(boton_especial)
		var sprite_jefe = "res://Assets/Combate/anokoS.png"
		tipo_elem = TIPOS_POSIBLES.pick_random()
		
		configurar_boton(boton_especial, sprite_jefe, tipo_elem)
		
		DatosGlobales.enemigo_fijado = true
		DatosGlobales.tipo_elemental_fijado = tipo_elem
		DatosGlobales.guardar_partida()
		
		if label_recompensa_esp:
			label_recompensa_esp.text = "¡FIN!"
	else:
		mostrar_y_activar(boton_facil)
		mostrar_y_activar(boton_dificil)
		
		# Generamos monstruo fácil y su tipo elemental único
		var idx_f = randi() % FACILES.size()
		var sprite_facil = FACILES[idx_f]
		indice_f = idx_f + 1
		var t_facil = TIPOS_POSIBLES.pick_random()
		
		# Generamos monstruo difícil y su tipo elemental único
		var idx_d = randi() % DIFICILES.size()
		var sprite_dificil = DIFICILES[idx_d]
		indice_d = idx_d + 1
		var t_dificil = TIPOS_POSIBLES.pick_random()
		
		configurar_boton(boton_facil, sprite_facil, t_facil)
		configurar_boton(boton_dificil, sprite_dificil, t_dificil)
		
		# GUARDAMOS AMBOS FIJOS EN EL ARCHIVO DE INMEDIATO
		DatosGlobales.enemigo_fijado = true
		DatosGlobales.id_facil_fijado = indice_f
		DatosGlobales.id_dificil_fijado = indice_d
		DatosGlobales.tipo_facil_fijado = t_facil
		DatosGlobales.tipo_dificil_fijado = t_dificil
		DatosGlobales.guardar_partida()
		
		if label_recompensa_f:
			label_recompensa_f.text = " +" + str(recompensa_f)
		if label_recompensa_d:
			label_recompensa_d.text = " +" + str(recompensa_d)

func mostrar_y_activar(boton: TextureButton) -> void:
	if boton:
		boton.show()
		boton.disabled = false

func ocultar_y_desactivar(boton: TextureButton) -> void:
	if boton:
		boton.hide()
		boton.disabled = true

func configurar_boton(boton: TextureButton, ruta_imagen: String, tipo: String) -> void:
	boton.texture_normal = load(ruta_imagen)
		
	var nodo_papel = boton.get_node_or_null("Papel")
	var nodo_roca = boton.get_node_or_null("Roca")
	var nodo_tijeras = boton.get_node_or_null("Tijeras")
	
	if nodo_papel: nodo_papel.visible = (tipo == "papel")
	if nodo_roca: nodo_roca.visible = (tipo == "roca")
	if nodo_tijeras: nodo_tijeras.visible = (tipo == "tijeras")

# --- ACCIONES AL PRESIONAR CADA TEXTUREBUTTON ---

func _on_facil_pressed() -> void:
	var tex_path = $Facil.texture_normal.resource_path
	for i in range(FACILES.size()):
		if FACILES[i] == tex_path:
			indice_f = i + 1
			break
	tipo_elem = obtener_tipo_activo($Facil)
	
	fijar_y_guardar_eleccion("facil", indice_f, DatosGlobales.id_dificil_fijado, tipo_elem)

func _on_dificil_pressed() -> void:
	var tex_path = $Dificil.texture_normal.resource_path
	if "ElefanteS" in tex_path: indice_d = 1
	elif "ChikabuS" in tex_path: indice_d = 2
	elif "Quimera1S" in tex_path: indice_d = 3
	elif "MascaraS" in tex_path: indice_d = 4
	
	tipo_elem = obtener_tipo_activo($Dificil)
	
	fijar_y_guardar_eleccion("dificil", DatosGlobales.id_facil_fijado, indice_d, tipo_elem)

func _on_especial_pressed() -> void:
	var dia = DatosGlobales.dia_actual
	if dia == 1:
		var tex_path = $Especial.texture_normal.resource_path
		for i in range(FACILES.size()):
			if FACILES[i] == tex_path:
				indice_f = i + 1
				break
		tipo_elem = obtener_tipo_activo($Especial)
		fijar_y_guardar_eleccion("facil", indice_f, 1, tipo_elem)
	elif dia == 5:
		tipo_elem = obtener_tipo_activo($Especial)
		fijar_y_guardar_eleccion("especial_5", 1, 1, tipo_elem)
	elif dia == 10:
		tipo_elem = obtener_tipo_activo($Especial)
		fijar_y_guardar_eleccion("especial_10", 1, 1, tipo_elem)

func obtener_tipo_activo(boton: TextureButton) -> String:
	var p = boton.get_node_or_null("Papel")
	var r = boton.get_node_or_null("Roca")
	var t = boton.get_node_or_null("Tijeras")
	if p and p.visible: return "papel"
	if r and r.visible: return "roca"
	if t and t.visible: return "tijeras"
	return "roca"

# --- MÉTODO PARA FIJAR LA ELECCIÓN DEL JUGADOR Y COMENZAR ---
func fijar_y_guardar_eleccion(tipo_sel_str: String, idx_f: int, idx_d: int, elemento: String) -> void:
	DatosGlobales.tipo_seleccion_elegida = tipo_sel_str
	DatosGlobales.indice_facil_elegido = idx_f
	DatosGlobales.indice_dificil_elegido = idx_d
	DatosGlobales.tipo_elemental_elegido = elemento
	
	DatosGlobales.enemigo_fijado = true
	DatosGlobales.guardar_partida()
	
	finalizar_eleccion()

func finalizar_eleccion() -> void:
	print("✅ Elección registrada. Tipo: ", DatosGlobales.tipo_seleccion_elegida, " | Elemento: ", DatosGlobales.tipo_elemental_elegido)
	hide()
	
	var combate_nodo = get_parent()
	if combate_nodo and combate_nodo.has_method("comenzar_combate"):
		combate_nodo.comenzar_combate()

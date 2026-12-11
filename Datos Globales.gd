extends Node

const RUTA_GUARDADO = "user://guardado_chiikawa_defence.save"

# ==============================================================================
# --- VALORES POR DEFECTO AL INICIAR "NUEVO JUEGO" (EDITA SOLO AQUÍ) ---
# ==============================================================================
const DIA_INICIAL: int = 1
const COMIDA_INICIAL: int = 30
const MONEDAS_INICIALES: int = 0
const VIDA_MAX_CASA_INICIAL: float = 1000.0
const VIDA_ACTUAL_CASA_INICIAL: float = 1000.0
# ==============================================================================

var dia_actual: int = DIA_INICIAL
var es_fase_noche: bool = false
var combate_terminado: bool = false 

var comida_actual: int = COMIDA_INICIAL
var monedas_actuales: int = MONEDAS_INICIALES 

var vida_max_casa: float = VIDA_MAX_CASA_INICIAL
var vida_actual_casa: float = VIDA_ACTUAL_CASA_INICIAL
var vida_casa_inicio_combate: float = VIDA_ACTUAL_CASA_INICIAL

# --- DATOS DEL ENEMIGO SELECCIONADO EN EL POPUP ---
var tipo_seleccion_elegida: String = "" 
var indice_facil_elegido: int = 1     
var indice_dificil_elegido: int = 1   
var tipo_elemental_elegido: String = "roca" 

# --- VARIABLES ANTI-TRAMPA (GUARDAN LOS DOS MONSTRUOS DEL DÍA INDEPENDIENTEMENTE) ---
var enemigo_fijado: bool = false
var id_facil_fijado: int = 1
var id_dificil_fijado: int = 1
var tipo_facil_fijado: String = "roca"
var tipo_dificil_fijado: String = "roca"
var tipo_elemental_fijado: String = "roca"
var tipo_seleccion_fijada: String = ""

const STATS_BASE_PERSONAJES = {
	"chiikawa":  {"tipo": "papel",   "rol": "Distancia Básica",  "vida": 100.0, "ataque": 25.0, "defensa": 5.0},
	"hachiware": {"tipo": "tijeras", "rol": "Equilibrado Básico", "vida": 130.0, "ataque": 20.0, "defensa": 10.0},
	"usagi":     {"tipo": "roca",    "rol": "Tanque Básico",     "vida": 250.0, "ataque": 12.0, "defensa": 20.0},
	"kurimanju": {"tipo": "papel",   "rol": "Distancia Fuerte",  "vida": 180.0, "ataque": 50.0, "defensa": 10.0},
	"momonga":   {"tipo": "roca",    "rol": "Tanque Pesado",     "vida": 400.0, "ataque": 18.0, "defensa": 35.0},
	"rakko":     {"tipo": "tijeras", "rol": "Legendario",          "vida": 320.0, "ataque": 60.0, "defensa": 25.0}
}

const REEMBOLSOS_COMIDA = {
	"chiikawa": 15,
	"hachiware": 25,
	"usagi": 30,
	"kurimanju": 45,
	"momonga": 50,
	"rakko": 60
}

var mejoras_personajes = {
	"chiikawa":  {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0},
	"hachiware": {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0},
	"usagi":     {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0},
	"kurimanju": {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0},
	"momonga":   {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0},
	"rakko":     {"vida_lvl": 0, "ataque_lvl": 0, "defensa_lvl": 0}
}

# --- TABLA CENTRALIZADA DE STATS DE ENEMIGOS POR DÍA Y DIFICULTAD ---
const TABLA_ENEMIGOS_DIAS = {
	1:  {"facil": {"vida": 2500.0, "escudo": 600.0, "ataque": 15.0, "velocidad": 35.0}, "dificil": {"vida": 2500.0, "escudo": 600.0, "ataque": 15.0, "velocidad": 35.0}, "recompensa_facil": 100, "recompensa_dificil": 100},
	2:  {"facil": {"vida": 3200.0, "escudo": 750.0, "ataque": 18.0, "velocidad": 36.0}, "dificil": {"vida": 4000.0, "escudo": 900.0, "ataque": 21.0, "velocidad": 38.0}, "recompensa_facil": 120, "recompensa_dificil": 150},
	3:  {"facil": {"vida": 4100.0, "escudo": 950.0, "ataque": 22.0, "velocidad": 37.0}, "dificil": {"vida": 5100.0, "escudo": 1150.0, "ataque": 25.0, "velocidad": 39.5}, "recompensa_facil": 150, "recompensa_dificil": 180},
	4:  {"facil": {"vida": 5200.0, "escudo": 1200.0, "ataque": 26.0, "velocidad": 38.0}, "dificil": {"vida": 6400.0, "escudo": 1450.0, "ataque": 30.0, "velocidad": 41.0}, "recompensa_facil": 170, "recompensa_dificil": 200},
	5:  {"facil": {"vida": 7500.0, "escudo": 1800.0, "ataque": 32.0, "velocidad": 40.0}, "dificil": {"vida": 7500.0, "escudo": 1800.0, "ataque": 32.0, "velocidad": 40.0}, "recompensa_facil": 250, "recompensa_dificil": 250}, 
	6:  {"facil": {"vida": 9500.0, "escudo": 2200.0, "ataque": 38.0, "velocidad": 41.0}, "dificil": {"vida": 11500.0, "escudo": 2600.0, "ataque": 43.0, "velocidad": 43.0}, "recompensa_facil": 250, "recompensa_dificil": 280},
	7:  {"facil": {"vida": 12000.0, "escudo": 2800.0, "ataque": 45.0, "velocidad": 42.0}, "dificil": {"vida": 14500.0, "escudo": 3300.0, "ataque": 50.0, "velocidad": 45.0}, "recompensa_facil": 270, "recompensa_dificil": 300},
	8:  {"facil": {"vida": 15000.0, "escudo": 3500.0, "ataque": 52.0, "velocidad": 43.5}, "dificil": {"vida": 18000.0, "escudo": 4100.0, "ataque": 58.0, "velocidad": 47.0}, "recompensa_facil": 300, "recompensa_dificil": 330},
	9:  {"facil": {"vida": 19000.0, "escudo": 4500.0, "ataque": 60.0, "velocidad": 45.0}, "dificil": {"vida": 22500.0, "escudo": 5200.0, "ataque": 67.0, "velocidad": 49.0}, "recompensa_facil": 350, "recompensa_dificil": 400},
	10: {"facil": {"vida": 25000.0, "escudo": 6000.0, "ataque": 75.0, "velocidad": 52.0}, "dificil": {"vida": 25000.0, "escudo": 6000.0, "ataque": 75.0, "velocidad": 52.0}, "recompensa_facil": 500, "recompensa_dificil": 500}  
}

func obtener_stats_enemigo_actual() -> Dictionary:
	var d = clamp(dia_actual, 1, 10)
	var es_dificil = (tipo_seleccion_elegida == "dificil") or (dia_actual == 5 or dia_actual == 10 or dia_actual == 1)
	
	if TABLA_ENEMIGOS_DIAS.has(d):
		if es_dificil:
			return TABLA_ENEMIGOS_DIAS[d]["dificil"]
		else:
			return TABLA_ENEMIGOS_DIAS[d]["facil"]
			
	return {"vida": 2500.0, "escudo": 600.0, "ataque": 15.0, "velocidad": 35.0}

func obtener_recompensa_actual(victoria: bool, porcentaje_vida_restante_monstruo: float = 0.0) -> int:
	var d = clamp(dia_actual, 1, 10)
	var es_dificil = (tipo_seleccion_elegida == "dificil")
	var base_monedas = 100
	
	if TABLA_ENEMIGOS_DIAS.has(d):
		if es_dificil or d == 1 or d == 5 or d == 10:
			base_monedas = TABLA_ENEMIGOS_DIAS[d]["recompensa_dificil"]
		else:
			base_monedas = TABLA_ENEMIGOS_DIAS[d]["recompensa_facil"]
			
	if not victoria:
		var porcentaje_danio_hecho = clamp(1.0 - porcentaje_vida_restante_monstruo, 0.0, 1.0)
		base_monedas = round(base_monedas * porcentaje_danio_hecho * 0.5)
		
	return base_monedas

func obtener_stat_actual(nombre_personaje: String, stat: String) -> float:
	if not STATS_BASE_PERSONAJES.has(nombre_personaje): return 0.0
	
	var base = STATS_BASE_PERSONAJES[nombre_personaje][stat]
	var lvl = 0
	
	if stat == "vida": lvl = mejoras_personajes[nombre_personaje]["vida_lvl"]
	elif stat == "ataque": lvl = mejoras_personajes[nombre_personaje]["ataque_lvl"]
	elif stat == "defensa": lvl = mejoras_personajes[nombre_personaje]["defensa_lvl"]
	
	var multiplicador = 1.0 + (float(lvl) * 0.15)
	return base * multiplicador

func iniciar_nueva_partida() -> void:
	if FileAccess.file_exists(RUTA_GUARDADO):
		DirAccess.remove_absolute(RUTA_GUARDADO)
		print("🗑️ Archivo de guardado anterior eliminado.")

	dia_actual = DIA_INICIAL
	es_fase_noche = false
	combate_terminado = false
	comida_actual = COMIDA_INICIAL
	monedas_actuales = MONEDAS_INICIALES
	vida_max_casa = VIDA_MAX_CASA_INICIAL
	vida_actual_casa = VIDA_ACTUAL_CASA_INICIAL
	vida_casa_inicio_combate = VIDA_ACTUAL_CASA_INICIAL
	
	enemigo_fijado = false
	tipo_seleccion_elegida = ""
	indice_facil_elegido = 1
	indice_dificil_elegido = 1
	tipo_elemental_elegido = "roca"
	
	id_facil_fijado = 1
	id_dificil_fijado = 1
	tipo_facil_fijado = "roca"
	tipo_dificil_fijado = "roca"
	tipo_elemental_fijado = "roca"
	tipo_seleccion_fijada = ""
	
	for p in mejoras_personajes.keys():
		mejoras_personajes[p]["vida_lvl"] = 0
		mejoras_personajes[p]["ataque_lvl"] = 0
		mejoras_personajes[p]["defensa_lvl"] = 0
		
	guardar_partida()
	print("🎮 ¡Nueva partida iniciada! Día: ", dia_actual, " | Comida: ", comida_actual, " | Monedas: ", monedas_actuales, " | Vida Casa: ", vida_actual_casa)

# --- GUARDADO EN TIEMPO REAL ---
func guardar_partida() -> void:
	var datos = {
		"dia_actual": dia_actual,
		"es_fase_noche": es_fase_noche,
		"combate_terminado": combate_terminado,
		"comida_actual": comida_actual,
		"monedas_actuales": monedas_actuales,
		"vida_max_casa": vida_max_casa,
		"vida_actual_casa": vida_actual_casa,
		"vida_casa_inicio_combate": vida_casa_inicio_combate,
		"mejoras_personajes": mejoras_personajes,
		"enemigo_fijado": enemigo_fijado,
		"tipo_seleccion_elegida": tipo_seleccion_elegida,
		"indice_facil_elegido": indice_facil_elegido,
		"indice_dificil_elegido": indice_dificil_elegido,
		"tipo_elemental_elegido": tipo_elemental_elegido,
		"id_facil_fijado": id_facil_fijado,
		"id_dificil_fijado": id_dificil_fijado,
		"tipo_facil_fijado": tipo_facil_fijado,
		"tipo_dificil_fijado": tipo_dificil_fijado,
		"tipo_elemental_fijado": tipo_elemental_fijado,
		"tipo_seleccion_fijada": tipo_seleccion_fijada
	}
	var archivo = FileAccess.open(RUTA_GUARDADO, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(datos))
		print("💾 ¡Progreso guardado correctamente en archivo!")

# --- CARGA DE PARTIDA ---
func cargar_partida() -> bool:
	if FileAccess.file_exists(RUTA_GUARDADO):
		var archivo = FileAccess.open(RUTA_GUARDADO, FileAccess.READ)
		if archivo:
			var resultado = JSON.parse_string(archivo.get_as_text())
			if resultado:
				dia_actual = resultado.get("dia_actual", DIA_INICIAL)
				es_fase_noche = resultado.get("es_fase_noche", false)
				combate_terminado = resultado.get("combate_terminado", false)
				comida_actual = resultado.get("comida_actual", COMIDA_INICIAL)
				monedas_actuales = resultado.get("monedas_actuales", MONEDAS_INICIALES)
				vida_max_casa = resultado.get("vida_max_casa", VIDA_MAX_CASA_INICIAL)
				vida_actual_casa = resultado.get("vida_actual_casa", VIDA_ACTUAL_CASA_INICIAL)
				vida_casa_inicio_combate = resultado.get("vida_casa_inicio_combate", vida_actual_casa if vida_actual_casa > 0.0 else VIDA_ACTUAL_CASA_INICIAL)
				mejoras_personajes = resultado.get("mejoras_personajes", mejoras_personajes)
				
				enemigo_fijado = resultado.get("enemigo_fijado", false)
				tipo_seleccion_elegida = resultado.get("tipo_seleccion_elegida", "")
				indice_facil_elegido = resultado.get("indice_facil_elegido", 1)
				indice_dificil_elegido = resultado.get("indice_dificil_elegido", 1)
				tipo_elemental_elegido = resultado.get("tipo_elemental_elegido", "roca")
				id_facil_fijado = resultado.get("id_facil_fijado", 1)
				id_dificil_fijado = resultado.get("id_dificil_fijado", 1)
				tipo_facil_fijado = resultado.get("tipo_facil_fijado", "roca")
				tipo_dificil_fijado = resultado.get("tipo_dificil_fijado", "roca")
				tipo_elemental_fijado = resultado.get("tipo_elemental_fijado", "roca")
				tipo_seleccion_fijada = resultado.get("tipo_seleccion_fijada", "")
				
				print("📂 ¡Partida cargada desde archivo! Comida: ", comida_actual, " | Monedas: ", monedas_actuales)
				return true
	return false

extends Control

@export var velocidad: float = 40.0
var esta_atacando: bool = false  

const POSICION_DETENCION: float = 590.0  

# Colores hexadecimales del 1 al 9
const HEX_COLORES_1_A_9: Array[String] = [
	"#97c172", # 1
	"#e43234", # 2
	"#f49029", # 3
	"#f8e53b", # 4
	"#4e8ac0", # 5
	"#8752b7", # 6
	"#ea82af", # 7
	"#54c7c2", # 8
	"#c7429b"  # 9
]

# --- VARIABLES DE VIDA Y ESCUDO ---
var escudo_max: float = 0.0
var escudo_actual: float = 0.0
var escudo_roto: bool = false 

var vida_max: float = 0.0
var vida_actual: float = 0.0

@onready var anim_movimientos: AnimatedSprite2D = get_node_or_null("Movimientos")
@onready var area_ataque: Area2D = $ataque
@onready var barra_escudo: ProgressBar = $Escudo
@onready var barra_vida: ProgressBar = $Vida

var _reproduciendo_danio_final: bool = false
var _escudo_roto_anterior: bool = false

func _ready() -> void:
	if anim_movimientos and anim_movimientos.sprite_frames:
		var sf := anim_movimientos.sprite_frames
		if sf.has_animation("Caminar"):
			sf.set_animation_loop("Caminar", true)
		if sf.has_animation("Ataque"):
			sf.set_animation_loop("Ataque", true)
		for nombre_danio in ["Daño", "Danio"]:
			if sf.has_animation(nombre_danio):
				sf.set_animation_loop(nombre_danio, false)
		if not anim_movimientos.is_connected("animation_finished", _on_movimientos_animation_finished):
			anim_movimientos.animation_finished.connect(_on_movimientos_animation_finished)

	if area_ataque:
		if not area_ataque.is_connected("area_entered", _on_ataque_area_entered):
			area_ataque.area_entered.connect(_on_ataque_area_entered)
		
	# --- OBTENEMOS LOS STATS Y LA VELOCIDAD DESDE LA TABLA DEL DÍA Y DIFICULTAD ---
	var stats_enemigo = DatosGlobales.obtener_stats_enemigo_actual()
	escudo_max = stats_enemigo["escudo"]
	vida_max = stats_enemigo["vida"]
	velocidad = stats_enemigo["velocidad"] # ¡Velocidad dinámica según la dificultad!
	
	escudo_actual = escudo_max
	vida_actual = vida_max
	escudo_roto = false
	_escudo_roto_anterior = false
	_reproduciendo_danio_final = false
	
	# --- COORDENADAS EXACTAS PARA FÁCIL ---
	position = Vector2(1685.0, 520.0)

	# --- VARIANTE DE COLOR (1 A 9) EN $Movimientos ---
	var indice_color := int(DatosGlobales.indice_facil_elegido)
	if indice_color <= 0:
		indice_color = 1
	aplicar_color_moustro_1_a_9(indice_color)
	
	actualizar_barras()
	_actualizar_animacion_enemigo(true)
	print("✨ ¡Enemigo fácil generado! Color #", indice_color, " | Escudo: ", escudo_max, " | Vida: ", vida_max, " | Velocidad: ", velocidad)

func aplicar_color_moustro_1_a_9(numero_1_a_9: int) -> void:
	if not anim_movimientos:
		return

	var mat := anim_movimientos.material as ShaderMaterial
	if mat == null:
		var shader_res := load("res://cambio_verde.gdshader") as Shader
		if shader_res:
			mat = ShaderMaterial.new()
			mat.shader = shader_res
			anim_movimientos.material = mat
		else:
			return
	else:
		mat = mat.duplicate() as ShaderMaterial
		anim_movimientos.material = mat

	var idx := clampi(numero_1_a_9 - 1, 0, HEX_COLORES_1_A_9.size() - 1)
	var hex_str: String = HEX_COLORES_1_A_9[idx]
	var col := Color.html(hex_str)

	# En el 1 (#97c172) dejamos el tinte apagado para conservar su verde original tal cual
	var tinte: float = 0.0 if idx == 0 else 1.0

	mat.set_shader_parameter("color_objetivo", col)
	mat.set_shader_parameter("aplicar_tinte", tinte)

func _process(delta: float) -> void:
	var nivel_principal = get_parent()
	if nivel_principal and "partida_iniciada" in nivel_principal and not nivel_principal.partida_iniciada:
		return

	# Si el escudo estaba roto y se recuperó, volvemos al ciclo normal de Caminar o Ataque
	if _escudo_roto_anterior and not escudo_roto:
		_reproduciendo_danio_final = false
		_actualizar_animacion_enemigo(true)
	_escudo_roto_anterior = escudo_roto

	# --- REANUDAR MARCHA SI EL PERSONAJE FUE DERROTADO ---
	if esta_atacando and position.x > POSICION_DETENCION:
		if area_ataque:
			var cuerpos_tocando = false
			for area in area_ataque.get_overlapping_areas():
				if area.name == "cuerpo":
					var p = area.get_parent()
					if p and p.is_in_group("personajes"):
						cuerpos_tocando = true
						break
			if not cuerpos_tocando:
				esta_atacando = false
				print("🚶‍♂️ ¡Personaje derrotado! El enemigo fácil continúa su camino.")

	if not esta_atacando:
		position.x -= velocidad * delta
		
		if position.x <= POSICION_DETENCION:
			position.x = POSICION_DETENCION  
			esta_atacando = true
			print("¡El enemigo fácil llegó a la casa y se detuvo a atacarla!")

	_actualizar_animacion_enemigo()

func _actualizar_animacion_enemigo(forzar: bool = false) -> void:
	if not anim_movimientos or not anim_movimientos.sprite_frames:
		return
	if _reproduciendo_danio_final:
		return

	var sf := anim_movimientos.sprite_frames
	var anim_objetivo := "Ataque" if esta_atacando else "Caminar"

	if not sf.has_animation(anim_objetivo):
		return
	sf.set_animation_loop(anim_objetivo, true)

	if forzar or anim_movimientos.animation != anim_objetivo:
		anim_movimientos.play(anim_objetivo)
	elif not anim_movimientos.is_playing():
		anim_movimientos.play(anim_objetivo)

func _reproducir_animacion_romper_escudo() -> void:
	if not anim_movimientos or not anim_movimientos.sprite_frames:
		return
	var sf := anim_movimientos.sprite_frames
	var anim_danio := ""
	for nombre_danio in ["Daño", "Danio"]:
		if sf.has_animation(nombre_danio):
			anim_danio = nombre_danio
			break
	if anim_danio == "":
		return

	sf.set_animation_loop(anim_danio, false)
	_reproduciendo_danio_final = true
	anim_movimientos.play(anim_danio)

func _on_movimientos_animation_finished() -> void:
	if not anim_movimientos or not anim_movimientos.sprite_frames:
		return
	if anim_movimientos.animation in ["Daño", "Danio"]:
		var sf := anim_movimientos.sprite_frames
		var total_frames := sf.get_frame_count(anim_movimientos.animation)
		if total_frames > 0:
			anim_movimientos.stop()
			anim_movimientos.animation = anim_movimientos.animation
			anim_movimientos.frame = total_frames - 1

func actualizar_barras() -> void:
	if barra_escudo:
		barra_escudo.min_value = 0.0
		barra_escudo.max_value = escudo_max
		if escudo_roto:
			barra_escudo.value = 0.0
			barra_escudo.visible = false 
		else:
			barra_escudo.visible = true
			barra_escudo.value = escudo_actual
		
	if barra_vida:
		barra_vida.min_value = 0.0
		barra_vida.max_value = vida_max
		barra_vida.value = vida_actual

# --- FUNCIÓN DE DAÑO CÍCLICA ---
func recibir_danio(cantidad: float) -> void:
	if not escudo_roto and escudo_actual > 0:
		escudo_actual -= cantidad
		if escudo_actual <= 0:
			escudo_actual = 0
			escudo_roto = true 
			_escudo_roto_anterior = true
			_reproducir_animacion_romper_escudo()
			soltar_material_lireron()
			print("🛡️ ¡Escudo roto! El siguiente daño afectará la vida.")
	else:
		vida_actual -= cantidad
		if vida_actual <= 0:
			vida_actual = 0
			derrotar_monstruo()
			
	actualizar_barras()

func soltar_material_lireron() -> void:
	print("✨ [MATERIAL] ¡Se soltó lirerón debido a la ruptura del escudo!")

func derrotar_monstruo() -> void:
	print("¡Enemigo fácil derrotado por completo!")
	
	var nivel_principal = get_parent()
	if nivel_principal and nivel_principal.has_method("ganar_combate_sobrevivir"):
		nivel_principal.ganar_combate_sobrevivir()
	
	queue_free()

func _on_ataque_area_entered(area: Area2D) -> void:
	var nodo_padre = area.get_parent()
	
	if area.name == "cuerpo" and nodo_padre != self:
		esta_atacando = true
		_actualizar_animacion_enemigo()
		print("¡El área de ataque del enemigo fácil detectó el cuerpo de un personaje y se detuvo!")

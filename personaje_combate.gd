extends TextureRect

@export var velocidad: float = 60.0
var esta_atacando: bool = false

# --- VARIABLES DE VIDA Y STATS ---
@export var nombre_personaje: String = "chiikawa" 

var vida_maxima: float = 100.0
var vida_actual: float = 100.0
var rol_personaje: String = ""

@onready var area_ataque: Area2D = $ataque
@onready var barra_vida: ProgressBar = $Vida 
@onready var anim_movimiento: AnimatedSprite2D = $Movimiento

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	if anim_movimiento:
		anim_movimiento.process_mode = Node.PROCESS_MODE_INHERIT
		_configurar_animaciones_en_bucle()

	if area_ataque:
		if not area_ataque.is_connected("area_entered", _on_ataque_area_entered):
			area_ataque.area_entered.connect(_on_ataque_area_entered)
		
	# Obtenemos stats y rol desde DatosGlobales
	vida_maxima = DatosGlobales.obtener_stat_actual(nombre_personaje, "vida")
	vida_actual = vida_maxima 
	
	if DatosGlobales.STATS_BASE_PERSONAJES.has(nombre_personaje):
		rol_personaje = DatosGlobales.STATS_BASE_PERSONAJES[nombre_personaje].get("rol", "")
	
	if barra_vida:
		barra_vida.min_value = 0.0
		barra_vida.max_value = 100.0
		barra_vida.step = 1.0
		actualizar_barra_vida()
		
	_actualizar_estado_animacion("Caminar")
	print("¡Personaje ", nombre_personaje, " invocado con rol: ", rol_personaje)

func _configurar_animaciones_en_bucle() -> void:
	if not anim_movimiento or not anim_movimiento.sprite_frames:
		return
	var sf: SpriteFrames = anim_movimiento.sprite_frames
	for nombre_anim in ["Caminar", "Combate"]:
		if sf.has_animation(nombre_anim):
			sf.set_animation_loop(nombre_anim, true)
			if sf.get_animation_speed(nombre_anim) <= 0.0:
				sf.set_animation_speed(nombre_anim, 6.0)

func _actualizar_estado_animacion(nombre_anim: String) -> void:
	if not anim_movimiento or not anim_movimiento.sprite_frames:
		return
	var sf: SpriteFrames = anim_movimiento.sprite_frames
	if not sf.has_animation(nombre_anim):
		return
	if anim_movimiento.animation != nombre_anim:
		anim_movimiento.animation = nombre_anim
		anim_movimiento.frame = 0
		anim_movimiento.play()
	elif not anim_movimiento.is_playing():
		anim_movimiento.play()

func _process(delta: float) -> void:
	if not esta_atacando:
		position.x += velocidad * delta
		_actualizar_estado_animacion("Caminar")
	else:
		_actualizar_estado_animacion("Combate")

func actualizar_barra_vida() -> void:
	if barra_vida:
		barra_vida.value = (vida_actual / vida_maxima) * 100.0

# --- CÁLCULO DE DAÑO RECIBIDO CON DEFENSA SEGURA Y DESVENTAJA ---
func recibir_danio(cantidad_bruta: float, tipo_monstruo: String = "") -> void:
	# 1. Obtenemos la defensa actual del personaje (con sus mejoras de nivel)
	var defensa_actual = DatosGlobales.obtener_stat_actual(nombre_personaje, "defensa")
	
	# 2. Fórmula de mitigación por porcentaje equilibrado (Ej: cada punto de defensa reduce ligeramente el daño, 
	# garantizando que la defensa nunca reste de forma plana ni destruya la lógica).
	# Porcentaje de reducción = defensa / (defensa + 50). Ejemplo: con 50 de defensa reduces el daño a la mitad (50%).
	var factor_reduccion = defensa_actual / (defensa_actual + 50.0)
	var daño_tras_defensa = cantidad_bruta * (1.0 - factor_reduccion)
	
	# 3. Comprobamos si el monstruo tiene desventaja contra este personaje (lo que hace que el personaje reciba más daño)
	var tipo_personaje = DatosGlobales.STATS_BASE_PERSONAJES[nombre_personaje]["tipo"]
	var multiplicador_recibido = 1.0
	
	if tipo_monstruo != "":
		# Si el monstruo es débil ante el personaje, significa que el personaje sufre desventaja al recibir su ataque directo (recibe 1.3x más daño, por ejemplo)
		if (tipo_monstruo == "papel" and tipo_personaje == "roca") or \
		   (tipo_monstruo == "roca" and tipo_monstruo == "tijeras") or \
		   (tipo_monstruo == "tijeras" and tipo_personaje == "papel"):
			multiplicador_recibido = 1.3 # ¡Desventaja defensiva! Recibe un 30% más de daño
	
	var daño_final = max(1.0, daño_tras_defensa * multiplicador_recibido)
	
	vida_actual -= daño_final
	if vida_actual < 0:
		vida_actual = 0
		
	actualizar_barra_vida()
	print("🛡️ El personaje ", nombre_personaje, " recibió ", daño_final, " de daño (Defensa mitigó. Vida restante: ", vida_actual, ")")
	
	if vida_actual <= 0:
		morir()

func morir() -> void:
	var nivel_principal = get_parent()
	if nivel_principal:
		if "personajes_activos" in nivel_principal:
			nivel_principal.personajes_activos -= 1
		
		# Reembolso de comida al morir (ya implementado y funcionando)
		if nivel_principal.has_method("sumar_comida"):
			var reembolso = DatosGlobales.REEMBOLSOS_COMIDA.get(nombre_personaje, 15)
			nivel_principal.sumar_comida(reembolso)
			print("🍲 Reembolso de comida por baja de ", nombre_personaje, ": +", reembolso)
		
	queue_free()

func _on_ataque_area_entered(area: Area2D) -> void:
	var nodo_padre = area.get_parent()
	
	if area.name == "cuerpo" and nodo_padre and nodo_padre != self:
		if nodo_padre.has_method("recibir_danio") and not nodo_padre.is_in_group("personajes"):
			if "Distancia" in rol_personaje:
				pass
				
			esta_atacando = true
			_actualizar_estado_animacion("Combate")
			print("El personaje ", nombre_personaje, " entró en combate contra el enemigo: ", nodo_padre.name)

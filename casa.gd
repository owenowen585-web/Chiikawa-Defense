extends Control

# --- REFERENCIA A LA BARRA DE VIDA DE LA CASA ---
@onready var barra_vida: ProgressBar = $Vida
@onready var anim_danio: AnimatedSprite2D = get_node_or_null("Daño")

const NIVELES_ANIMACION: Array[int] = [100, 80, 60, 40, 20, 0]

var _animacion_actual: String = ""

func _ready() -> void:
	# Corrección de seguridad: Si al iniciar la escena la vida está en 0 o menos, 
	# le damos un respiro al jugador para que pueda reintentar sin morir al instante.
	if DatosGlobales.vida_actual_casa <= 0:
		DatosGlobales.vida_actual_casa = 100.0 # O la cantidad que prefieras para reintentar
		DatosGlobales.guardar_partida()
		print("🛡️ Vida de la casa restaurada a un valor seguro para el reintento.")
		
	actualizar_barra_casa()
	actualizar_animacion_danio()

func _process(delta: float) -> void:
	if barra_vida:
		actualizar_barra_casa()
	actualizar_animacion_danio()

func actualizar_barra_casa() -> void:
	if barra_vida:
		barra_vida.min_value = 0.0
		barra_vida.max_value = DatosGlobales.vida_max_casa
		barra_vida.value = DatosGlobales.vida_actual_casa

func _obtener_nombre_animacion_por_porcentaje(porcentaje: float) -> String:
	if porcentaje <= 0.0:
		return "0"
	if porcentaje >= 100.0:
		return "100"

	# Redondea al escalón de 20 más cercano (ej. 55% -> 60; si prefieres bajar 55% -> 40, usa floor(porcentaje / 20.0) * 20.0)
	var escalon := int(round(porcentaje / 20.0)) * 20
	escalon = clampi(escalon, 0, 100)
	return str(escalon)

func actualizar_animacion_danio() -> void:
	if not anim_danio:
		return

	var vida_max: float = DatosGlobales.vida_max_casa
	if vida_max <= 0.0:
		vida_max = 100.0

	var porcentaje: float = clampf((DatosGlobales.vida_actual_casa / vida_max) * 100.0, 0.0, 100.0)
	var anim_objetivo: String = _obtener_nombre_animacion_por_porcentaje(porcentaje)

	if anim_danio.sprite_frames and not anim_danio.sprite_frames.has_animation(anim_objetivo):
		# Respaldo por si algún nombre no existe exactamente
		for candidato in ["100", "80", "60", "40", "20", "0"]:
			if anim_danio.sprite_frames.has_animation(candidato):
				anim_objetivo = candidato
				break

	if anim_danio.sprite_frames and anim_danio.sprite_frames.has_animation(anim_objetivo):
		if _animacion_actual != anim_objetivo or anim_danio.animation != anim_objetivo:
			_animacion_actual = anim_objetivo
			anim_danio.play(anim_objetivo)

func recibir_danio(cantidad: float) -> void:
	DatosGlobales.vida_actual_casa -= cantidad
	if DatosGlobales.vida_actual_casa < 0:
		DatosGlobales.vida_actual_casa = 0
		
	actualizar_barra_casa()
	actualizar_animacion_danio()
	print("¡La casa recibió daño! Vida actual: ", DatosGlobales.vida_actual_casa)
	
	if DatosGlobales.vida_actual_casa <= 0:
		destruir_casa()

func destruir_casa() -> void:
	print("¡La casa ha sido destruida por el monstruo!")
	actualizar_animacion_danio()

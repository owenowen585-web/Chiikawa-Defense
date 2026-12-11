extends ColorRect

@onready var img_1: CanvasItem = $"1"
@onready var img_2: CanvasItem = $"2"
@onready var img_3: CanvasItem = $"3"
@onready var img_4: CanvasItem = $"4"

@onready var btn_anterior: BaseButton = $Anterior
@onready var btn_siguiente: BaseButton = $Siguiente
@onready var btn_omitir: BaseButton = $Omitir
@onready var btn_empezar: BaseButton = $Empezar

var pagina_actual: int = 1

func _ready() -> void:
	pagina_actual = 1
	actualizar_comic()

func _process(delta: float) -> void:
	pass

func actualizar_comic() -> void:
	var imagenes: Array[CanvasItem] = [img_1, img_2, img_3, img_4]
	for i in range(imagenes.size()):
		if imagenes[i]:
			imagenes[i].visible = (i == pagina_actual - 1)
			
	if btn_omitir:
		btn_omitir.show()
		btn_omitir.disabled = false
		
	if pagina_actual == 1:
		if btn_anterior:
			btn_anterior.hide()
			btn_anterior.disabled = true
		if btn_siguiente:
			btn_siguiente.show()
			btn_siguiente.disabled = false
		if btn_empezar:
			btn_empezar.hide()
			btn_empezar.disabled = true
			
	elif pagina_actual == 2 or pagina_actual == 3:
		if btn_anterior:
			btn_anterior.show()
			btn_anterior.disabled = false
		if btn_siguiente:
			btn_siguiente.show()
			btn_siguiente.disabled = false
		if btn_empezar:
			btn_empezar.hide()
			btn_empezar.disabled = true
			
	elif pagina_actual == 4:
		if btn_anterior:
			btn_anterior.show()
			btn_anterior.disabled = false
		if btn_siguiente:
			btn_siguiente.hide()
			btn_siguiente.disabled = true
		if btn_empezar:
			btn_empezar.show()
			btn_empezar.disabled = false

func _on_anterior_pressed() -> void:
	if pagina_actual > 1:
		pagina_actual -= 1
		actualizar_comic()

func _on_siguiente_pressed() -> void:
	if pagina_actual < 4:
		pagina_actual += 1
		actualizar_comic()

func _on_omitir_pressed() -> void:
	ir_a_combate()

func _on_empezar_pressed() -> void:
	ir_a_combate()

func ir_a_combate() -> void:
	var cambio = get_tree().change_scene_to_file("res://combate.tscn")
	if cambio != OK:
		print("¡ERROR: No se pudo cambiar a la escena de combate!")

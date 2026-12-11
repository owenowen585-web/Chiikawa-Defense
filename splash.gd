extends Control

@export var siguiente_escena: String = "res://menu_inicial.tscn"
@export var permitir_saltar: bool = true

@onready var video_player: VideoStreamPlayer = $VideoPlayer

func _ready() -> void:
	if video_player:
		if not video_player.finished.is_connected(_on_video_finished):
			video_player.finished.connect(_on_video_finished)
		if not video_player.is_playing():
			video_player.play()
	else:
		_ir_a_siguiente_escena()

func _input(event: InputEvent) -> void:
	if not permitir_saltar:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_ir_a_siguiente_escena()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_ir_a_siguiente_escena()

func _on_video_finished() -> void:
	_ir_a_siguiente_escena()

func _ir_a_siguiente_escena() -> void:
	if siguiente_escena != "":
		get_tree().change_scene_to_file(siguiente_escena)

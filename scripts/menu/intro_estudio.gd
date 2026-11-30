extends Control

# Intro del estudio: el logo aparece, se mantiene y se funde hacia el menú.
# Cualquier tecla, clic o botón del mando la salta.

const ESCENA_MENU := "res://escenas/escenas_menu/menu.tscn"
const APARECER := 0.8
const MANTENER := 1.6
const DESAPARECER := 0.6

@onready var logo: TextureRect = $Logo

var _saliendo := false

func _ready() -> void:
	logo.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(logo, "modulate:a", 1.0, APARECER).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(MANTENER)
	tween.tween_callback(_salir)

func _unhandled_input(event: InputEvent) -> void:
	var pulsado := (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.is_pressed()
	if pulsado:
		get_viewport().set_input_as_handled()
		_salir()

func _salir() -> void:
	if _saliendo:
		return
	_saliendo = true
	var tween := create_tween()
	tween.tween_property(logo, "modulate:a", 0.0, DESAPARECER).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func(): get_tree().change_scene_to_file(ESCENA_MENU))

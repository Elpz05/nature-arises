# ajustes_manager.gd (Autoload)
extends Node

signal hud_debug_cambiado(activo: bool)
signal numeros_dano_cambiado(activo: bool)
signal escala_ui_cambiada(porcentaje: int)
signal pantalla_completa_cambiada(activa: bool)

const RUTA_CONFIG = "user://ajustes.cfg"
const ESCALAS_UI := [100, 125, 150]
const BUSES_AUDIO := {"master": "Master", "music": "Music", "sfx": "SFX", "ambience": "Ambience"}
var config = ConfigFile.new()

# Ventana por defecto cuando no está a pantalla completa: siempre cabe en el
# escritorio (con su barra de título y la barra de tareas) y se puede redimensionar.
const VENTANA := Vector2i(1600, 900)
const FRACCION_MAXIMA_ESCRITORIO := 0.9

func _ready() -> void:
	cargar_ajustes()
	aplicar_pantalla.call_deferred()

# F11 o Alt+Intro alternan la pantalla completa en cualquier momento.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var tecla: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if tecla == KEY_F11 or (tecla in [KEY_ENTER, KEY_KP_ENTER] and event.alt_pressed):
		establecer_pantalla_completa(not pantalla_completa_activa())
		get_viewport().set_input_as_handled()

# El juego exportado arranca a pantalla completa; desde el editor, en ventana.
func pantalla_completa_activa() -> bool:
	var activa: Variant = config.get_value("pantalla", "completa", OS.has_feature("template"))
	return activa if activa is bool else OS.has_feature("template")

func establecer_pantalla_completa(activa: bool) -> void:
	config.set_value("pantalla", "completa", activa)
	guardar_ajustes()
	aplicar_pantalla()
	pantalla_completa_cambiada.emit(activa)

func aplicar_pantalla() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ventana := get_window()
	if pantalla_completa_activa():
		ventana.mode = Window.MODE_FULLSCREEN
		return
	ventana.mode = Window.MODE_WINDOWED
	var escritorio := DisplayServer.screen_get_usable_rect(ventana.current_screen)
	var maximo := Vector2(escritorio.size) * FRACCION_MAXIMA_ESCRITORIO
	var escala := minf(1.0, minf(maximo.x / VENTANA.x, maximo.y / VENTANA.y))
	ventana.size = Vector2i(Vector2(VENTANA) * escala)
	ventana.position = escritorio.position + (escritorio.size - ventana.size) / 2

func hud_debug_activo() -> bool:
	var activo: Variant = config.get_value("interfaz", "hud_debug", false)
	return activo is bool and activo

func establecer_hud_debug(activo: bool) -> void:
	config.set_value("interfaz", "hud_debug", activo)
	guardar_ajustes()
	hud_debug_cambiado.emit(activo)

func numeros_dano_activos() -> bool:
	var activo: Variant = config.get_value("interfaz", "numeros_dano", true)
	return activo if activo is bool else true

func establecer_numeros_dano(activo: bool) -> void:
	config.set_value("interfaz", "numeros_dano", activo)
	guardar_ajustes()
	numeros_dano_cambiado.emit(activo)

func escala_ui() -> int:
	var porcentaje: Variant = config.get_value("interfaz", "escala_ui", 100)
	return porcentaje if porcentaje is int and porcentaje in ESCALAS_UI else 100

func establecer_escala_ui(porcentaje: int) -> void:
	if porcentaje not in ESCALAS_UI or porcentaje == escala_ui():
		return
	config.set_value("interfaz", "escala_ui", porcentaje)
	guardar_ajustes()
	escala_ui_cambiada.emit(porcentaje)

func guardar_ajustes() -> void:
	for clave in BUSES_AUDIO:
		var bus := AudioServer.get_bus_index(BUSES_AUDIO[clave])
		config.set_value("audio", clave, AudioServer.get_bus_volume_db(bus))
		config.set_value("audio", clave + "_mute", AudioServer.is_bus_mute(bus))
	config.save(RUTA_CONFIG)

func cargar_ajustes() -> void:
	var err = config.load(RUTA_CONFIG)
	if err != OK:
		return  # no existe archivo todavía (primera vez que se abre el juego)

	for clave in BUSES_AUDIO:
		var bus := AudioServer.get_bus_index(BUSES_AUDIO[clave])
		var volumen: Variant = config.get_value("audio", clave, 0.0)
		var silencio: Variant = config.get_value("audio", clave + "_mute", false)
		var decibelios := 0.0
		if (volumen is float or volumen is int) and is_finite(float(volumen)):
			decibelios = clampf(float(volumen), -80.0, 0.0)
		AudioServer.set_bus_volume_db(bus, decibelios)
		AudioServer.set_bus_mute(bus, silencio is bool and silencio)

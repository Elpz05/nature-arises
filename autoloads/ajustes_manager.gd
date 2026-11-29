# ajustes_manager.gd (Autoload)
extends Node

signal hud_debug_cambiado(activo: bool)
signal numeros_dano_cambiado(activo: bool)
signal escala_ui_cambiada(porcentaje: int)

const RUTA_CONFIG = "user://ajustes.cfg"
const ESCALAS_UI := [100, 125, 150]
const BUSES_AUDIO := {"master": "Master", "music": "Music", "sfx": "SFX", "ambience": "Ambience"}
var config = ConfigFile.new()

func _ready() -> void:
	cargar_ajustes()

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

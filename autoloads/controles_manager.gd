extends Node

signal controles_cambiados

enum Tipo { TECLADO_MOUSE, MANDO }

var acciones_configurables := ["Clic Izquierdo", 
"Clic Derecho", "Pausa", "Elemento Natura", 
"Elemento Flamma", "Elemento Aqua", "Elemento Terra", 
"Elemento Electricitas", "Elemento Glacies", "Elemento Venenum", "Pala", "Iniciar Ronda",
"Casilla Planta 0", "Casilla Planta 1", 
"Casilla Planta 2", "Casilla Planta 3", 
"Casilla Planta 4", "Casilla Planta 5", 
"Casilla Planta 6", "Izquierda", "Derecha", "Arriba",
"Abajo", "Confirmar", "Confirmar tablero", "Atras", "Usar Elemento",
"Cambiar Casilla Izquierda", "Cambiar Casilla Derecha",
"Alternar Elemento o Planta", "Alternar Desafio", "Cambiar Prioridad", "Mejorar Arbol",
"Detalles de Ronda", "Abrir Codice", "Cambiar Velocidad"]

var valores_por_defecto: Dictionary = {}

func _ready() -> void:
	guardar_valores_por_defecto()
	cargar_controles()
	_sincronizar_ui()

func _sincronizar_ui():
	var espacio := InputEventKey.new()
	espacio.physical_keycode = KEY_SPACE
	for accion in acciones_configurables:
		if accion != "Iniciar Ronda":
			for evento in InputMap.action_get_events(accion):
				if evento is InputEventKey and evento.is_match(espacio, true):
					InputMap.action_erase_event(accion, evento)
	if not InputMap.event_is_action(espacio, "Iniciar Ronda", true):
		InputMap.action_add_event("Iniciar Ronda", espacio)
	var aliases := {"ui_accept": "Confirmar", "ui_cancel": "Atras", "ui_left": "Izquierda", "ui_right": "Derecha", "ui_up": "Arriba", "ui_down": "Abajo"}
	for alias in aliases:
		var accion: String = aliases[alias]
		InputMap.action_erase_events(alias)
		for evento in InputMap.action_get_events(accion):
			InputMap.action_add_event(alias, evento.duplicate())

func etiqueta_accion(accion: String) -> String:
	for evento in InputMap.action_get_events(accion):
		if evento is InputEventKey:
			var partes: PackedStringArray = []
			if evento.ctrl_pressed:
				partes.append("Ctrl")
			if evento.alt_pressed:
				partes.append("Alt")
			if evento.shift_pressed:
				partes.append("Shift")
			if evento.meta_pressed:
				partes.append("Meta")
			partes.append(nombre_tecla(evento.physical_keycode if evento.physical_keycode != 0 else evento.keycode))
			return "+".join(partes)
	for evento in InputMap.action_get_events(accion):
		if evento is InputEventJoypadButton:
			return "Pad %d" % (evento.button_index + 1)
		return texto_evento(evento)
	return "—"

# Nombres en español para la interfaz (Godot los da en inglés).
const TECLAS_ES := {
	"Space": "Espacio", "Enter": "Intro", "Kp Enter": "Intro numérico", "Escape": "Esc",
	"Backspace": "Retroceso", "Delete": "Supr", "Insert": "Insert", "Tab": "Tab",
	"Shift": "Mayús", "Ctrl": "Ctrl", "Alt": "Alt", "Up": "Arriba", "Down": "Abajo",
	"Left": "Izquierda", "Right": "Derecha", "Home": "Inicio", "End": "Fin",
	"PageUp": "Re Pág", "PageDown": "Av Pág", "CapsLock": "Bloq Mayús",
}
const RATON_ES := {
	MOUSE_BUTTON_LEFT: "Clic izquierdo", MOUSE_BUTTON_RIGHT: "Clic derecho",
	MOUSE_BUTTON_MIDDLE: "Clic central", MOUSE_BUTTON_WHEEL_UP: "Rueda arriba",
	MOUSE_BUTTON_WHEEL_DOWN: "Rueda abajo",
}
const MANDO_ES := {
	JOY_BUTTON_A: "Mando A", JOY_BUTTON_B: "Mando B", JOY_BUTTON_X: "Mando X", JOY_BUTTON_Y: "Mando Y",
	JOY_BUTTON_BACK: "Mando Select", JOY_BUTTON_START: "Mando Start",
	JOY_BUTTON_LEFT_STICK: "Stick izquierdo (pulsar)", JOY_BUTTON_RIGHT_STICK: "Stick derecho (pulsar)",
	JOY_BUTTON_LEFT_SHOULDER: "Mando LB", JOY_BUTTON_RIGHT_SHOULDER: "Mando RB",
	JOY_BUTTON_DPAD_UP: "Cruceta arriba", JOY_BUTTON_DPAD_DOWN: "Cruceta abajo",
	JOY_BUTTON_DPAD_LEFT: "Cruceta izquierda", JOY_BUTTON_DPAD_RIGHT: "Cruceta derecha",
}
const EJES_ES := {
	JOY_AXIS_LEFT_X: ["Stick izquierdo ←", "Stick izquierdo →"], JOY_AXIS_LEFT_Y: ["Stick izquierdo ↑", "Stick izquierdo ↓"],
	JOY_AXIS_RIGHT_X: ["Stick derecho ←", "Stick derecho →"], JOY_AXIS_RIGHT_Y: ["Stick derecho ↑", "Stick derecho ↓"],
	JOY_AXIS_TRIGGER_LEFT: ["Gatillo izquierdo", "Gatillo izquierdo"], JOY_AXIS_TRIGGER_RIGHT: ["Gatillo derecho", "Gatillo derecho"],
}

func nombre_tecla(codigo: Key) -> String:
	var nombre := OS.get_keycode_string(codigo)
	return TECLAS_ES.get(nombre, nombre)

func texto_evento(evento: InputEvent) -> String:
	if evento is InputEventKey:
		var codigo: Key = evento.physical_keycode if evento.physical_keycode != 0 else evento.keycode
		var partes: PackedStringArray = []
		for modificador in [[evento.ctrl_pressed, "Ctrl"], [evento.alt_pressed, "Alt"], [evento.shift_pressed, "Mayús"]]:
			if modificador[0]:
				partes.append(modificador[1])
		partes.append(nombre_tecla(codigo))
		return "+".join(partes)
	if evento is InputEventMouseButton:
		return RATON_ES.get(evento.button_index, "Botón de ratón %d" % evento.button_index)
	if evento is InputEventJoypadButton:
		return MANDO_ES.get(evento.button_index, "Mando botón %d" % evento.button_index)
	if evento is InputEventJoypadMotion and EJES_ES.has(evento.axis):
		return EJES_ES[evento.axis][0 if evento.axis_value < 0.0 else 1]
	return evento.as_text()

func guardar_valores_por_defecto() -> void:
	for accion in acciones_configurables:
		valores_por_defecto[accion] = InputMap.action_get_events(accion).duplicate(true)

func es_del_tipo(evento: InputEvent, tipo: Tipo) -> bool:
	if tipo == Tipo.TECLADO_MOUSE:
		return evento is InputEventKey or evento is InputEventMouseButton
	return evento is InputEventJoypadButton or evento is InputEventJoypadMotion

func texto_actual(accion: String, tipo: Tipo) -> String:
	for e in InputMap.action_get_events(accion):
		if es_del_tipo(e, tipo):
			return texto_evento(e)
	return "Sin asignar"

func borrar_eventos_del_tipo(accion: String, tipo: Tipo) -> void:
	for e in InputMap.action_get_events(accion):
		if es_del_tipo(e, tipo):
			InputMap.action_erase_event(accion, e)

func restablecer_todo() -> void:
	for accion in acciones_configurables:
		InputMap.action_erase_events(accion)
		for e in valores_por_defecto[accion]:
			InputMap.action_add_event(accion, e)
	guardar_controles()

func guardar_controles() -> void:
	var config := ConfigFile.new()
	for accion in acciones_configurables:
		config.set_value("controles", accion, InputMap.action_get_events(accion))
	config.save("user://controles.cfg")
	_sincronizar_ui()
	controles_cambiados.emit()

func cargar_controles() -> void:
	var config := ConfigFile.new()
	if config.load("user://controles.cfg") != OK:
		return
	_aplicar_perfil(config)

func _aplicar_perfil(config: ConfigFile) -> void:
	for accion in acciones_configurables:
		if not config.has_section_key("controles", accion):
			if accion in ["Elemento Electricitas", "Pala"]:
				InputMap.action_erase_events(accion)
			continue
		var eventos = config.get_value("controles", accion)
		if eventos is Array:
			InputMap.action_erase_events(accion)
			for e in eventos:
				if e is InputEvent:
					InputMap.action_add_event(accion, e)
	# Los atajos nuevos solo heredan los valores que no chocan con el perfil.
	for accion in ["Iniciar Ronda", "Alternar Desafio", "Cambiar Prioridad", "Mejorar Arbol", "Detalles de Ronda", "Abrir Codice", "Cambiar Velocidad"]:
		if config.has_section_key("controles", accion):
			continue
		for evento in InputMap.action_get_events(accion):
			var tipo := Tipo.TECLADO_MOUSE if es_del_tipo(evento, Tipo.TECLADO_MOUSE) else Tipo.MANDO
			if not buscar_conflicto(evento, accion, tipo).is_empty():
				InputMap.action_erase_event(accion, evento)
	if not config.has_section_key("controles", "Confirmar tablero"):
		InputMap.action_erase_events("Confirmar tablero")
		for codigo in [KEY_E, KEY_F]:
			var tecla := InputEventKey.new()
			tecla.physical_keycode = codigo
			if buscar_conflicto(tecla, "Confirmar tablero", Tipo.TECLADO_MOUSE).is_empty():
				InputMap.action_add_event("Confirmar tablero", tecla)
				break

func buscar_conflicto(evento: InputEvent, accion_actual: String, tipo: Tipo) -> String:
	if accion_actual == "Confirmar tablero" and evento is InputEventKey \
			and not (evento.ctrl_pressed or evento.alt_pressed or evento.shift_pressed or evento.meta_pressed) \
			and (evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER] or evento.keycode in [KEY_ENTER, KEY_KP_ENTER]):
		return "Iniciar Ronda"
	if accion_actual != "Iniciar Ronda" and evento is InputEventKey:
		var espacio := InputEventKey.new()
		espacio.physical_keycode = KEY_SPACE
		if evento.is_match(espacio, true):
			return "Iniciar Ronda"
	for accion in acciones_configurables:
		if accion == accion_actual:
			continue
		for e in InputMap.action_get_events(accion):
			if not es_del_tipo(e, tipo):
				continue
			if eventos_equivalentes(e, evento):
				return accion
	return ""

func eventos_equivalentes(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		var codigo_a: Key = a.physical_keycode if a.physical_keycode != 0 else a.keycode
		var codigo_b: Key = b.physical_keycode if b.physical_keycode != 0 else b.keycode
		var mismo_codigo := codigo_a == codigo_b
		return mismo_codigo and a.shift_pressed == b.shift_pressed and a.ctrl_pressed == b.ctrl_pressed and a.alt_pressed == b.alt_pressed and a.meta_pressed == b.meta_pressed
	if a is InputEventMouseButton and b is InputEventMouseButton:
		return a.button_index == b.button_index
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return a.button_index == b.button_index
	if a is InputEventJoypadMotion and b is InputEventJoypadMotion:
		return a.axis == b.axis and sign(a.axis_value) == sign(b.axis_value)
	return false

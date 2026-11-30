extends Control

const ESCALA_UI = preload("res://scripts/HUD/escala_interfaz.gd")
const ESTRELLAS = preload("res://scripts/HUD/estrellas.gd")
const CAMPANA = preload("res://scripts/nivel/campana.gd")
const FUENTE = preload("res://fuentes/PixelOperatorMono-Bold.ttf")

const DORADO := Color("#ffd75e")
const TINTA := Color("#2a1d0c")
const ATENUADO := Color(0.68, 0.68, 0.68)
const ELEVACION_SELECCION := 1.05

@onready var slot1: Button = %Slot1
@onready var slot2: Button = %Slot2
@onready var slot3: Button = %Slot3
@onready var boton_volver: Button = %Volver
@onready var boton_seleccionar: Button = %Seleccionar
@onready var boton_eliminar: Button = %EliminarFile

@onready var estados: Array[Label] = [
	$ContenedorSlots/Slot1/labelArchivo1,
	$ContenedorSlots/Slot2/labelArchivo2,
	$ContenedorSlots/Slot3/labelArchivo3,
]

var slots: Array[Button]
var slot_seleccionado: Button = null
var dialogo: ConfirmationDialog
# Fila para rejugar cualquier nivel ya alcanzado de la partida seleccionada.
var fila_niveles: HBoxContainer
# Por tarjeta: contenido (textos y estrellas), marco dorado y cinta de selección.
var _fichas: Array[Dictionary] = []
var _ayuda: Label

func _ready() -> void:
	slots = [slot1, slot2, slot3]

	for slot in slots:
		# Sin toggle: el primer clic elige la partida y el segundo la abre.
		slot.toggle_mode = false
		slot.text = ""
		slot.pressed.connect(_on_slot_pulsado.bind(slot))
		_fichas.append(_crear_ficha(slot))

	boton_seleccionar.pressed.connect(_on_seleccionar_pressed)
	boton_eliminar.pressed.connect(_on_eliminar_pressed)

	dialogo = ConfirmationDialog.new()
	dialogo.dialog_text = "¿Eliminar este archivo? No se puede deshacer."
	dialogo.theme = preload("res://fuentes/interfaz.tres")
	dialogo.confirmed.connect(_borrar_confirmado)
	add_child(dialogo)
	for control in [dialogo.get_label(), dialogo.get_ok_button(), dialogo.get_cancel_button()]:
		ESCALA_UI.aplicar(control, Ajustes.escala_ui())

	_ayuda = Label.new()
	_ayuda.name = "Ayuda"
	_ayuda.text = "Elige un archivo y vuelve a pulsarlo para jugar"
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ayuda.add_theme_font_override("font", FUENTE)
	_ayuda.add_theme_font_size_override("font_size", 26)
	_ayuda.add_theme_color_override("font_color", Color("#f3ead2"))
	_ayuda.add_theme_color_override("font_outline_color", Color.BLACK)
	_ayuda.add_theme_constant_override("outline_size", 8)
	_ayuda.anchor_right = 1.0
	_ayuda.offset_top = 190.0
	_ayuda.offset_bottom = 230.0
	_ayuda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ayuda)

	fila_niveles = HBoxContainer.new()
	fila_niveles.name = "Niveles"
	fila_niveles.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_niveles.add_theme_constant_override("separation", 22)
	fila_niveles.theme = preload("res://fuentes/interfaz.tres")
	fila_niveles.anchor_left = 0.0
	fila_niveles.anchor_right = 1.0
	fila_niveles.anchor_top = 1.0
	fila_niveles.anchor_bottom = 1.0
	fila_niveles.offset_top = -222.0
	fila_niveles.offset_bottom = -128.0
	fila_niveles.hide()
	add_child(fila_niveles)
	_refrescar()
	_actualizar_seleccion(false)
	$Acciones.move_child(boton_eliminar, 1)
	add_child(ESCALA_UI.new())
	UIInputManager.inicializar(slot1)

	MusicaManager.reproducir(preload("res://audios/menu_musica/Forest 01.ogg"))

func _input(event: InputEvent) -> void:
	UIInputManager.manejar_input(event, get_viewport(), slot1)

# --- Tarjetas ---

func _etiqueta(tamano: int, color: Color) -> Label:
	var etiqueta := Label.new()
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.add_theme_font_override("font", FUENTE)
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiqueta

func _crear_ficha(slot: Button) -> Dictionary:
	var contenido := VBoxContainer.new()
	contenido.name = "Contenido"
	contenido.set_anchors_preset(Control.PRESET_FULL_RECT)
	contenido.offset_left = 28.0
	contenido.offset_right = -28.0
	contenido.offset_top = 80.0
	contenido.offset_bottom = -28.0
	contenido.alignment = BoxContainer.ALIGNMENT_CENTER
	contenido.add_theme_constant_override("separation", 14)
	contenido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estado := _etiqueta(30, TINTA)
	var nombre := _etiqueta(24, Color("#5a3f22"))
	var estrellas := ESTRELLAS.new(0, 34.0)
	var total := _etiqueta(22, TINTA)
	for nodo in [estado, nombre, estrellas, total]:
		contenido.add_child(nodo)
	slot.add_child(contenido)

	# Marco dorado alrededor de toda la tarjeta (incluida su cabecera).
	var marco := Control.new()
	marco.name = "Marco"
	marco.set_anchors_preset(Control.PRESET_FULL_RECT)
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.draw.connect(func():
		var caja := Rect2(Vector2(-10, -34), marco.size + Vector2(20, 44))
		marco.draw_rect(caja.grow(4), Color(DORADO, 0.25), false, 10.0)
		marco.draw_rect(caja, DORADO, false, 6.0)
		for esquina in [caja.position, Vector2(caja.end.x, caja.position.y), Vector2(caja.position.x, caja.end.y), caja.end]:
			marco.draw_rect(Rect2(esquina - Vector2.ONE * 9, Vector2.ONE * 18), DORADO)
	)
	marco.hide()
	slot.add_child(marco)

	var cinta := _etiqueta(26, TINTA)
	cinta.name = "Cinta"
	cinta.text = "SELECCIONADO"
	cinta.autowrap_mode = TextServer.AUTOWRAP_OFF
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = DORADO
	fondo.border_color = TINTA
	fondo.set_border_width_all(3)
	fondo.set_content_margin_all(8)
	fondo.content_margin_left = 18
	fondo.content_margin_right = 18
	cinta.add_theme_stylebox_override("normal", fondo)
	cinta.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	cinta.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cinta.offset_top = -66.0
	cinta.offset_bottom = -22.0
	cinta.hide()
	slot.add_child(cinta)
	return {"estado": estado, "nombre": nombre, "estrellas": estrellas, "total": total, "marco": marco, "cinta": cinta}

func _refrescar() -> void:
	for i in slots.size():
		var ficha: Dictionary = _fichas[i]
		if not Guardado.existe(i):
			ficha.estado.text = "Nueva partida"
			ficha.nombre.text = "Empieza la campaña desde el primer nivel"
			ficha.estrellas.hide()
			ficha.total.hide()
			slots[i].tooltip_text = "Archivo %d · vacío" % (i + 1)
			continue
		var d: Dictionary = Guardado.validar_datos(Guardado.leer(i))
		var total_niveles: int = Guardado.NIVELES.size()
		var estrellas: int = Guardado.total_estrellas(d)
		var maximas: int = total_niveles * ESTRELLAS.TOTAL
		if Guardado.campana_completada(d):
			ficha.estado.text = "¡Campaña completada!"
			ficha.nombre.text = "Rejuega niveles para conseguir más estrellas"
		else:
			var actual: int = mini(d.nivel_actual, total_niveles - 1)
			ficha.estado.text = "Nivel %d de %d" % [actual + 1, total_niveles]
			ficha.nombre.text = CAMPANA.ETAPAS[actual].nombre
		# Estrellas de la partida en proporción a las posibles (0–3 dibujadas).
		ficha.estrellas.cantidad = roundi(3.0 * estrellas / maximas) if estrellas > 0 else 0
		ficha.estrellas.show()
		ficha.total.text = "%d / %d estrellas" % [estrellas, maximas]
		ficha.total.show()
		slots[i].tooltip_text = "Archivo %d · %s · %s" % [i + 1, ficha.estado.text, ficha.total.text]

# --- Selección ---

func _on_slot_pulsado(slot: Button) -> void:
	if slot_seleccionado == slot:
		_on_seleccionar_pressed()
		return
	slot_seleccionado = slot
	_actualizar_seleccion(true)

func _actualizar_seleccion(animar: bool) -> void:
	for i in slots.size():
		var slot := slots[i]
		var elegido := slot == slot_seleccionado
		_fichas[i].marco.visible = elegido
		_fichas[i].cinta.visible = elegido
		slot.modulate = Color.WHITE if elegido or slot_seleccionado == null else ATENUADO
		# boton_menu escala sobre escala_original al pasar el ratón o el foco.
		slot.escala_original = Vector2.ONE * (ELEVACION_SELECCION if elegido else 1.0)
		if elegido and animar:
			var rebote := slot.create_tween()
			slot.scale = Vector2.ONE * (ELEVACION_SELECCION + 0.07)
			rebote.tween_property(slot, "scale", slot.escala_original, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			slot._actualizar_visual()
	var i := slots.find(slot_seleccionado)
	var existe := i >= 0 and Guardado.existe(i)
	boton_seleccionar.disabled = i < 0
	boton_seleccionar.text = "Seleccionar" if i < 0 else ("Continuar" if existe else "Empezar")
	boton_seleccionar.modulate = Color(1, 1, 1, 0.45) if i < 0 else Color.WHITE
	boton_eliminar.disabled = not existe
	boton_eliminar.modulate = Color.WHITE if existe else Color(1, 1, 1, 0.45)
	_ayuda.text = "Elige un archivo y vuelve a pulsarlo para jugar" if i < 0 else "Pulsa otra vez el archivo o «%s» para jugar" % boton_seleccionar.text
	_mostrar_niveles()

func _mostrar_niveles() -> void:
	for hijo in fila_niveles.get_children():
		fila_niveles.remove_child(hijo)
		hijo.queue_free()
	var i := slots.find(slot_seleccionado)
	if i < 0 or not Guardado.existe(i):
		fila_niveles.hide()
		return
	var d: Dictionary = Guardado.validar_datos(Guardado.leer(i))
	var alcanzado: int = mini(d.nivel_actual, Guardado.NIVELES.size() - 1)
	if alcanzado <= 0:
		fila_niveles.hide()
		return
	var titulo := Label.new()
	titulo.text = "Niveles:"
	titulo.add_theme_font_size_override("font_size", 30)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	titulo.add_theme_color_override("font_outline_color", Color.BLACK)
	titulo.add_theme_constant_override("outline_size", 8)
	fila_niveles.add_child(titulo)
	var en_curso: int = -1 if Guardado.campana_completada(d) else alcanzado
	for n in alcanzado + 1:
		var celda := VBoxContainer.new()
		celda.add_theme_constant_override("separation", 4)
		var boton := Button.new()
		boton.name = "Nivel%d" % (n + 1)
		boton.text = str(n + 1)
		boton.custom_minimum_size = Vector2(100, 56)
		var nombre: String = CAMPANA.ETAPAS[n].nombre
		boton.tooltip_text = ("Continuar: nivel %d · %s" if n == en_curso else "Rejugar: nivel %d · %s") % [n + 1, nombre]
		if n == en_curso:
			# El nivel donde sigue la campaña se distingue en dorado.
			var destacado := StyleBoxFlat.new()
			destacado.bg_color = Color("#3d3214")
			destacado.border_color = DORADO
			destacado.set_border_width_all(4)
			boton.add_theme_stylebox_override("normal", destacado)
			boton.add_theme_color_override("font_color", DORADO)
		boton.pressed.connect(func(): Guardado.entrar(i, n))
		celda.add_child(boton)
		celda.add_child(ESTRELLAS.new(d.estrellas[n], 24.0))
		fila_niveles.add_child(celda)
	ESCALA_UI.aplicar(fila_niveles, Ajustes.escala_ui())
	fila_niveles.show()

func _on_seleccionar_pressed() -> void:
	if slot_seleccionado == null:
		return
	Guardado.entrar(slots.find(slot_seleccionado))

func _on_eliminar_pressed() -> void:
	if slot_seleccionado == null:
		return
	if not Guardado.existe(slots.find(slot_seleccionado)):
		return
	dialogo.popup_centered()

func _borrar_confirmado() -> void:
	var i := slots.find(slot_seleccionado)
	Guardado.borrar(i)
	_refrescar()
	_actualizar_seleccion(false)

func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/escenas_menu/menu.tscn")

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("Atras"):
		get_viewport().set_input_as_handled()
		if dialogo.visible:
			dialogo.hide()
		elif slot_seleccionado != null:
			# Atrás primero quita la selección; una segunda vez vuelve al menú.
			slot_seleccionado = null
			_actualizar_seleccion(false)
		else:
			_on_volver_pressed()

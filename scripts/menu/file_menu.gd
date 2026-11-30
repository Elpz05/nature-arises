extends Control

const ESCALA_UI = preload("res://scripts/HUD/escala_interfaz.gd")
const ESTRELLAS = preload("res://scripts/HUD/estrellas.gd")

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

func _ready() -> void:
	slots = [slot1, slot2, slot3]

	for slot in slots:
		slot.toggle_mode = true
		slot.toggled.connect(_on_slot_toggled.bind(slot))
		for estado in ["font_focus_color", "font_hover_color", "font_pressed_color"]:
			slot.add_theme_color_override(estado, Color.BLACK)

	boton_seleccionar.pressed.connect(_on_seleccionar_pressed)
	boton_eliminar.pressed.connect(_on_eliminar_pressed)

	dialogo = ConfirmationDialog.new()
	dialogo.dialog_text = "¿Eliminar este archivo? No se puede deshacer."
	dialogo.theme = preload("res://fuentes/interfaz.tres")
	dialogo.confirmed.connect(_borrar_confirmado)
	add_child(dialogo)
	for control in [dialogo.get_label(), dialogo.get_ok_button(), dialogo.get_cancel_button()]:
		ESCALA_UI.aplicar(control, Ajustes.escala_ui())

	fila_niveles = HBoxContainer.new()
	fila_niveles.name = "Niveles"
	fila_niveles.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_niveles.add_theme_constant_override("separation", 22)
	fila_niveles.theme = preload("res://fuentes/interfaz.tres")
	fila_niveles.anchor_left = 0.0
	fila_niveles.anchor_right = 1.0
	fila_niveles.anchor_top = 1.0
	fila_niveles.anchor_bottom = 1.0
	fila_niveles.offset_top = -238.0
	fila_niveles.offset_bottom = -132.0
	fila_niveles.hide()
	add_child(fila_niveles)
	_refrescar()
	$Acciones.move_child(boton_eliminar, 1)
	add_child(ESCALA_UI.new())
	UIInputManager.inicializar(slot1)
	
	MusicaManager.reproducir(preload("res://audios/menu_musica/Forest 01.ogg"))

func _input(event: InputEvent) -> void:
	UIInputManager.manejar_input(event, get_viewport(), slot1)

func _refrescar() -> void:
	for i in slots.size():
		if Guardado.existe(i):
			var d: Dictionary = Guardado.leer(i)
			var actual: int = d.get("nivel_actual", 0)
			var progreso := "Campaña\nCompletada" if Guardado.campana_completada(d) else "Nivel Actual\n%d/%d" % [mini(actual + 1, Guardado.NIVELES.size()), Guardado.NIVELES.size()]
			slots[i].text = progreso + "\nEstrellas %d/%d" % [Guardado.total_estrellas(d), Guardado.NIVELES.size() * ESTRELLAS.TOTAL]
		else:
			slots[i].text = "Nueva\nPartida"

func _on_slot_toggled(presionado: bool, slot: Button) -> void:
	if presionado:
		for otro in slots:
			if otro != slot:
				otro.button_pressed = false
		slot_seleccionado = slot
		boton_seleccionar.grab_focus()
	elif slot_seleccionado == slot:
		slot_seleccionado = null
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
	titulo.text = "Rejugar:"
	titulo.add_theme_font_size_override("font_size", 30)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	titulo.add_theme_color_override("font_outline_color", Color.BLACK)
	titulo.add_theme_constant_override("outline_size", 8)
	fila_niveles.add_child(titulo)
	for n in alcanzado + 1:
		var celda := VBoxContainer.new()
		celda.add_theme_constant_override("separation", 4)
		var boton := Button.new()
		boton.name = "Nivel%d" % (n + 1)
		boton.text = str(n + 1)
		boton.custom_minimum_size = Vector2(100, 56)
		boton.tooltip_text = "Jugar el nivel %d" % (n + 1)
		boton.pressed.connect(func(): Guardado.entrar(i, n))
		celda.add_child(boton)
		celda.add_child(ESTRELLAS.new(d.estrellas[n], 28.0))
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
	slot_seleccionado.button_pressed = false
	slot_seleccionado = null
	_mostrar_niveles()
	_refrescar()

func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/escenas_menu/menu.tscn")

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("Atras"):
		get_viewport().set_input_as_handled()
		if dialogo.visible:
			dialogo.hide()
		else:
			_on_volver_pressed()

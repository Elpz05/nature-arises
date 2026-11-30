extends Node2D

signal agua_recogida(cantidad: int)
signal reserva_cambiada(cantidad: int)

const CAPACIDAD := 5
const RADIO := 30.0
const ICONOS = preload("res://scripts/HUD/iconos_combate.gd")

var generando := false
var reserva := 0
var _fraccion := 0.0

func activar_generacion(activa: bool):
	generando = activa

func acumular(delta: float, produccion: float):
	if not generando or reserva >= CAPACIDAD or delta <= 0.0:
		return
	_fraccion += produccion * delta
	var completas := floori(_fraccion + 0.000001)
	if completas == 0:
		return
	reserva = mini(CAPACIDAD, reserva + completas)
	_fraccion = 0.0 if reserva == CAPACIDAD else maxf(0.0, _fraccion - completas)
	reserva_cambiada.emit(reserva)
	queue_redraw()

func contiene_punto(punto_global: Vector2) -> bool:
	return to_local(punto_global).length_squared() <= RADIO * RADIO

func recoger() -> bool:
	if reserva == 0:
		return false
	var cantidad := reserva
	reserva = 0
	reserva_cambiada.emit(reserva)
	queue_redraw()
	agua_recogida.emit(cantidad)
	return true

func _draw():
	preload("res://scripts/nivel/marcas_mundo.gd").pozo(self, reserva > 0)
	var texto := "%d/%d" % [reserva, CAPACIDAD]
	var fuente := ThemeDB.fallback_font
	var ancho := fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string_outline(fuente, Vector2(-ancho / 2.0, 6), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color.BLACK)
	draw_string(fuente, Vector2(-ancho / 2.0, 6), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

extends Control

# Tres estrellas dibujadas (llenas u oscuras): no dependen de que la fuente
# pixel tenga el carácter ★.

const TOTAL := 3
const LLENA := Color("#ffd75e")
const VACIA := Color(0.1, 0.12, 0.1, 0.55)
const BORDE := Color("#2a1d0c")

var cantidad := 0:
	set(valor):
		cantidad = clampi(valor, 0, TOTAL)
		accessibility_name = "%d de %d estrellas" % [cantidad, TOTAL]
		queue_redraw()
var lado := 28.0:
	set(valor):
		lado = valor
		custom_minimum_size = Vector2(lado * TOTAL + lado * 0.25 * (TOTAL - 1), lado)
		queue_redraw()

func _init(estrellas := 0, tamano := 28.0):
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	lado = tamano
	cantidad = estrellas

func _draw():
	var paso := lado * 1.25
	var inicio := (size.x - custom_minimum_size.x) / 2.0
	for i in TOTAL:
		var centro := Vector2(inicio + lado / 2.0 + i * paso, size.y / 2.0)
		var puntos := PackedVector2Array()
		for k in 10:
			var radio := lado / 2.0 if k % 2 == 0 else lado / 4.6
			var angulo := -PI / 2.0 + k * PI / 5.0
			puntos.append(centro + Vector2(cos(angulo), sin(angulo)) * radio)
		draw_colored_polygon(puntos, LLENA if i < cantidad else VACIA)
		puntos.append(puntos[0])
		draw_polyline(puntos, BORDE, 2.0, true)

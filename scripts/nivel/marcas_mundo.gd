extends RefCounted

# Marcas del tablero dibujadas como parte del mundo, en el mismo estilo pixel
# que el decorado (arte_bioma.gd): tierra labrada, pozas, losas de Terra, la
# cueva de entrada y el brocal del pozo. Las coordenadas son relativas al
# centro de la casilla (64 px). Los iconos planos se quedan para la interfaz.

const CONTORNO := Color("#1c1612")
const RESALTE := Color("#fff08a")

static func _poligono(lienzo: CanvasItem, centro: Vector2, puntos: Array, color: Color):
	var lista := PackedVector2Array()
	for p: Vector2 in puntos:
		lista.append(centro + p)
	lienzo.draw_colored_polygon(lista, color)

static func _borde(lienzo: CanvasItem, centro: Vector2, puntos: Array, color: Color, grosor := 3.0):
	var lista := PackedVector2Array()
	for p: Vector2 in puntos:
		lista.append(centro + p)
	lista.append(centro + puntos[0])
	lienzo.draw_polyline(lista, color, grosor)

const FORMA_PARCELA := [Vector2(-22, -18), Vector2(-16, -23), Vector2(17, -23), Vector2(23, -17),
	Vector2(23, 18), Vector2(17, 23), Vector2(-17, 23), Vector2(-22, 18)]

# Tierra labrada: un bancal oscuro con surcos claros y un brote.
static func parcela(lienzo: CanvasItem, centro: Vector2):
	_poligono(lienzo, centro + Vector2(2, 3), FORMA_PARCELA, Color(0, 0, 0, 0.28))
	_poligono(lienzo, centro, FORMA_PARCELA, Color("#5c3f27"))
	for i in range(4):
		var y := -15.0 + i * 10.0
		lienzo.draw_rect(Rect2(centro + Vector2(-17, y), Vector2(34, 4)), Color("#7a5534"))
		lienzo.draw_rect(Rect2(centro + Vector2(-17, y + 4), Vector2(34, 2)), Color("#3f2a19"))
	_borde(lienzo, centro, FORMA_PARCELA, CONTORNO, 2.0)
	lienzo.draw_rect(Rect2(centro + Vector2(-1, -4), Vector2(3, 8)), Color("#5f9a3a"))
	lienzo.draw_rect(Rect2(centro + Vector2(-6, -7), Vector2(6, 4)), Color("#7cc04a"))
	lienzo.draw_rect(Rect2(centro + Vector2(2, -9), Vector2(6, 4)), Color("#7cc04a"))

const FORMA_POZA := [Vector2(-26, -6), Vector2(-20, -20), Vector2(-4, -26), Vector2(14, -23),
	Vector2(26, -10), Vector2(26, 8), Vector2(16, 22), Vector2(-4, 26), Vector2(-20, 20), Vector2(-27, 8)]

# Poza de Aqua: agua con borde de piedras y reflejos.
static func poza(lienzo: CanvasItem, centro: Vector2):
	_poligono(lienzo, centro, FORMA_POZA, Color("#6f7a7d"))
	var agua: Array = FORMA_POZA.map(func(p: Vector2): return p * 0.78)
	_poligono(lienzo, centro, agua, Color("#2f78a8"))
	var fondo: Array = FORMA_POZA.map(func(p: Vector2): return p * 0.5 + Vector2(2, 3))
	_poligono(lienzo, centro, fondo, Color("#22587e"))
	lienzo.draw_rect(Rect2(centro + Vector2(-12, -8), Vector2(12, 3)), Color("#9fdcff"))
	lienzo.draw_rect(Rect2(centro + Vector2(4, 6), Vector2(8, 3)), Color("#7cc6ee"))
	for p: Vector2 in [Vector2(-22, -14), Vector2(18, -19), Vector2(22, 12), Vector2(-14, 20)]:
		lienzo.draw_rect(Rect2(centro + p - Vector2(4, 3), Vector2(8, 6)), Color("#9aa4a6"))
	_borde(lienzo, centro, FORMA_POZA, CONTORNO, 2.0)

# Puesto de Terra sobre el camino: un cimiento de losas de piedra con musgo,
# del tamaño de la casilla para que se lea bien sobre el camino.
static func puesto_terra(lienzo: CanvasItem, centro: Vector2):
	var base := Rect2(centro - Vector2.ONE * 24, Vector2.ONE * 48)
	lienzo.draw_rect(base.grow(3), CONTORNO)
	lienzo.draw_rect(base, Color("#6e6759"))
	for losa in [Rect2(-22, -22, 21, 21), Rect2(1, -22, 21, 21), Rect2(-22, 1, 21, 21), Rect2(1, 1, 21, 21)]:
		var r := Rect2(centro + losa.position, losa.size)
		lienzo.draw_rect(r, Color("#9a9383"))
		lienzo.draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), Color("#c2bba8"))
		lienzo.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), Color("#5e584c"))
	lienzo.draw_rect(Rect2(centro + Vector2(-20, 14), Vector2(9, 5)), Color("#6f9a46"))
	lienzo.draw_rect(Rect2(centro + Vector2(12, -8), Vector2(7, 4)), Color("#6f9a46"))
	lienzo.draw_rect(base.grow(3), Color("#e8d9a8"), false, 2.0)

# Entrada de bestias: boca de cueva de roca con un resplandor violeta dentro.
static func entrada(lienzo: CanvasItem, centro: Vector2):
	var roca := [Vector2(-30, 26), Vector2(-30, -6), Vector2(-20, -24), Vector2(0, -30),
		Vector2(20, -24), Vector2(30, -6), Vector2(30, 26)]
	_poligono(lienzo, centro + Vector2(2, 3), roca, Color(0, 0, 0, 0.3))
	_poligono(lienzo, centro, roca, Color("#5d5650"))
	_poligono(lienzo, centro, [Vector2(-20, -24), Vector2(0, -30), Vector2(20, -24), Vector2(8, -18), Vector2(-10, -18)], Color("#7f7870"))
	var boca := [Vector2(-18, 26), Vector2(-18, 0), Vector2(-10, -12), Vector2(0, -16),
		Vector2(10, -12), Vector2(18, 0), Vector2(18, 26)]
	_poligono(lienzo, centro, boca, Color("#1b1224"))
	_poligono(lienzo, centro + Vector2(0, 8), boca.map(func(p: Vector2): return p * 0.55), Color("#5b2f7a"))
	_poligono(lienzo, centro + Vector2(0, 12), boca.map(func(p: Vector2): return p * 0.28), Color("#b27adf"))
	_borde(lienzo, centro, roca, CONTORNO, 2.0)

# Resalte de una casilla válida al plantar: marco luminoso sobre la marca.
static func resalte(lienzo: CanvasItem, centro: Vector2):
	var marco := Rect2(centro - Vector2.ONE * 27, Vector2.ONE * 54)
	lienzo.draw_rect(marco, Color(RESALTE, 0.18))
	lienzo.draw_rect(marco, RESALTE, false, 3.0)
	for esquina in [marco.position, marco.position + Vector2(marco.size.x - 10, 0),
			marco.position + Vector2(0, marco.size.y - 10), marco.end - Vector2.ONE * 10]:
		lienzo.draw_rect(Rect2(esquina, Vector2.ONE * 10), RESALTE)

# Brocal del pozo con el agua acumulada; el contador lo dibuja el pozo.
static func pozo(lienzo: CanvasItem, lleno: bool):
	var aro := [Vector2(-28, -8), Vector2(-20, -22), Vector2(0, -28), Vector2(20, -22),
		Vector2(28, -8), Vector2(28, 10), Vector2(20, 22), Vector2(0, 27), Vector2(-20, 22), Vector2(-28, 10)]
	_poligono(lienzo, Vector2(2, 3), aro, Color(0, 0, 0, 0.3))
	_poligono(lienzo, Vector2.ZERO, aro, Color("#7b7368"))
	for p: Vector2 in [Vector2(-22, -12), Vector2(-6, -24), Vector2(12, -22), Vector2(24, -4), Vector2(18, 16), Vector2(-4, 22), Vector2(-22, 12)]:
		lienzo.draw_rect(Rect2(p - Vector2(5, 3), Vector2(10, 6)), Color("#a29a8c"))
	_poligono(lienzo, Vector2.ZERO, aro.map(func(p: Vector2): return p * 0.68), Color("#3aa0d8") if lleno else Color("#1d3440"))
	if lleno:
		lienzo.draw_rect(Rect2(Vector2(-10, -9), Vector2(11, 3)), Color("#b6ecff"))
	_borde(lienzo, Vector2.ZERO, aro, CONTORNO, 2.0)
	# Travesaño de madera con su cuerda.
	lienzo.draw_rect(Rect2(Vector2(-30, -34), Vector2(60, 6)), Color("#6b4a2d"))
	lienzo.draw_rect(Rect2(Vector2(-30, -34), Vector2(60, 2)), Color("#8d6a44"))
	lienzo.draw_rect(Rect2(Vector2(-1, -28), Vector2(2, 14)), Color("#c9b48a"))

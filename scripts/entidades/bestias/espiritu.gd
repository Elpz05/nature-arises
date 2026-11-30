extends CharacterBody2D

signal llego_a_meta(dano: int)
signal invocar_copia(tipo: String, tamano: String, progreso: float)
signal dano_recibido(cantidad: float, periodico: bool)

const TAMANO_CELDA := 64
const EfectoElemental = preload("res://scripts/entidades/bestias/efecto_elemental.gd")
const ICONOS = preload("res://scripts/HUD/iconos_combate.gd")
const ICONO_AURA := {"terra": "armadura", "electricitas": "rayo", "glacies": "hielo", "venenum": "veneno"}
const ICONO_MOVIMIENTO := {"natura": "raiz", "aqua": "confusion", "terra": "mareo", "electricitas": "retroceso", "glacies": "hielo"}
const DANO_CONTACTO := {"natura": 50, "flamma": 100, "aqua": 0, "terra": 100, "electricitas": 50, "glacies": 75, "venenum": 150}
const INTERVALO_CONTACTO := 1.0

const STATS := {
	"terra": {"vida": {"pequeno": 500, "mediano": 900, "grande": 1500},
			"vel": 0.2, "dano": {"pequeno": 2, "mediano": 3, "grande": 5}},
	"electricitas": {"vida": {"pequeno": 300, "mediano": 500, "grande": 1000},
			"vel": 0.6, "dano": {"pequeno": 2, "mediano": 3, "grande": 5}},
	"glacies": {"vida": {"pequeno": 350, "mediano": 550, "grande": 1050},
			"vel": 0.3, "dano": {"pequeno": 2, "mediano": 3, "grande": 5}},
	"venenum": {"vida": {"pequeno": 300, "mediano": 600, "grande": 900},
			"vel": 0.6, "dano": {"pequeno": 2, "mediano": 3, "grande": 5}},
	"natura": {"vida": {"pequeno": 200, "mediano": 500, "grande": 1000},
			"vel": 0.4, "dano": {"pequeno": 2, "mediano": 3, "grande": 5}},
	"flamma": {"vida": {"pequeno": 150, "mediano": 450, "grande": 800},
			"vel": 0.3, "dano": {"pequeno": 3, "mediano": 4, "grande": 6}},
	"aqua":   {"vida": {"pequeno": 200, "mediano": 500, "grande": 1000},
			"vel": 0.5, "dano": {"pequeno": 1, "mediano": 2, "grande": 3}},
}
const ESCALA := {"pequeno": 1.0, "mediano": 1.3, "grande": 1.6}

const SPRITES_PEQUENOS := {
	"natura": preload("res://sprites/beasts/natura/little/idle/beast_natura_little_idle.png"),
	"aqua": preload("res://sprites/beasts/aqua/little/idle/beast_aqua_little_idle.png"),
	"electricitas": preload("res://sprites/beasts/electricitas/little/idle/beast_electricitas_little_idle.png"),
	"flamma": preload("res://sprites/beasts/flamma/little/idle/beast_flamma_little_idle.png"),
	"glacies": preload("res://sprites/beasts/glacies/little/idle/beast_glacies_little_idle.png"),
	"terra": preload("res://sprites/beasts/terra/little/idle/beast_terra_little_idle.png"),
	"venenum": preload("res://sprites/beasts/venenum/little/idle/beast_venenum_little_idle.png"),
}
const SPRITES_MEDIANOS := {
	"natura": preload("res://sprites/beasts/natura/medium/idle/beast_natura_medium_idle.png"),
	"aqua": preload("res://sprites/beasts/aqua/medium/idle/beast_aqua_medium_idle.png"),
	"electricitas": preload("res://sprites/beasts/electricitas/medium/idle/beast_electricitas_medium_idle.png"),
	"flamma": preload("res://sprites/beasts/flamma/medium/idle/beast_flamma_medium_idle.png"),
	"glacies": preload("res://sprites/beasts/glacies/medium/idle/beast_glacies_medium_idle.png"),
	"terra": preload("res://sprites/beasts/terra/medium/idle/beast_terra_medium_idle.png"),
	"venenum": preload("res://sprites/beasts/venenum/medium/idle/beast_venenum_medium_idle.png"),
}
const SPRITES_GRANDES := {
	"natura": preload("res://sprites/beasts/natura/big/idle/beast_natura_big_idle.png"),
	"aqua": preload("res://sprites/beasts/aqua/big/idle/beast_aqua_big_idle.png"),
	"electricitas": preload("res://sprites/beasts/electricitas/big/idle/beast_electricitas_big_idle.png"),
	"flamma": preload("res://sprites/beasts/flamma/big/idle/beast_flamma_big_idle.png"),
	"glacies": preload("res://sprites/beasts/glacies/big/idle/beast_glacies_big_idle.png"),
	"terra": preload("res://sprites/beasts/terra/big/idle/beast_terra_big_idle.png"),
	"venenum": preload("res://sprites/beasts/venenum/big/idle/beast_venenum_big_idle.png"),
}
const DURACION_FOTOGRAMA := 0.25
# Tamaño en pantalla del dibujo de cada talla (px del tablero, casilla de 64 y
# camino de ~46): se lee de un vistazo sin desbordar el camino.
const TAMANO_VISUAL := {"pequeno": 36.0, "mediano": 44.0, "grande": 52.0}
# Zona realmente dibujada de cada tira de idle (unión de sus 6 fotogramas, en px
# del fotograma de 32). Precalculada: leer píxeles en tiempo de ejecución
# retiene texturas. Si se cambia un sprite, recalcular con su get_used_rect().
const ZONAS_DIBUJO := {
	"res://sprites/beasts/aqua/big/idle/beast_aqua_big_idle.png": Rect2(4, 3, 24, 28),
	"res://sprites/beasts/aqua/little/idle/beast_aqua_little_idle.png": Rect2(9, 18, 12, 13),
	"res://sprites/beasts/aqua/medium/idle/beast_aqua_medium_idle.png": Rect2(6, 13, 20, 18),
	"res://sprites/beasts/electricitas/big/idle/beast_electricitas_big_idle.png": Rect2(2, 0, 28, 31),
	"res://sprites/beasts/electricitas/little/idle/beast_electricitas_little_idle.png": Rect2(7, 11, 15, 20),
	"res://sprites/beasts/electricitas/medium/idle/beast_electricitas_medium_idle.png": Rect2(3, 5, 24, 26),
	"res://sprites/beasts/flamma/big/idle/beast_flamma_big_idle.png": Rect2(1, 0, 27, 31),
	"res://sprites/beasts/flamma/little/idle/beast_flamma_little_idle.png": Rect2(3, 12, 18, 19),
	"res://sprites/beasts/flamma/medium/idle/beast_flamma_medium_idle.png": Rect2(1, 2, 25, 29),
	"res://sprites/beasts/glacies/big/idle/beast_glacies_big_idle.png": Rect2(3, 0, 27, 31),
	"res://sprites/beasts/glacies/little/idle/beast_glacies_little_idle.png": Rect2(8, 18, 14, 13),
	"res://sprites/beasts/glacies/medium/idle/beast_glacies_medium_idle.png": Rect2(6, 9, 20, 22),
	"res://sprites/beasts/natura/big/idle/beast_natura_big_idle.png": Rect2(2, 0, 29, 31),
	"res://sprites/beasts/natura/little/idle/beast_natura_little_idle.png": Rect2(6, 14, 16, 17),
	"res://sprites/beasts/natura/medium/idle/beast_natura_medium_idle.png": Rect2(4, 8, 22, 23),
	"res://sprites/beasts/terra/big/idle/beast_terra_big_idle.png": Rect2(2, 0, 30, 31),
	"res://sprites/beasts/terra/little/idle/beast_terra_little_idle.png": Rect2(6, 15, 17, 16),
	"res://sprites/beasts/terra/medium/idle/beast_terra_medium_idle.png": Rect2(5, 5, 24, 26),
	"res://sprites/beasts/venenum/big/idle/beast_venenum_big_idle.png": Rect2(2, 0, 28, 31),
	"res://sprites/beasts/venenum/little/idle/beast_venenum_little_idle.png": Rect2(4, 15, 22, 16),
	"res://sprites/beasts/venenum/medium/idle/beast_venenum_medium_idle.png": Rect2(3, 11, 28, 20),
}

var tiempo_animacion := 0.0

@export var textura_pequeno: Texture2D
@export var textura_mediano: Texture2D
@export var textura_grande: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var colision: CollisionShape2D = $CollisionShape2D

@export_enum("natura", "flamma", "aqua", "terra", "electricitas", "glacies", "venenum") var tipo := "natura"
@export_enum("pequeno", "mediano", "grande") var tamano := "pequeno"
@export var es_divisor := false
var vida := 200.0
var vida_maxima := 200.0
var velocidad := 25.6
var muerto := false
var detenido := 0.0
var renacio := false
var clima := "despejado"
var factor_vida_ronda := 1.0
var factor_velocidad_ronda := 1.0
var bono_ventus := 0.0
var escala_sprite_base := Vector2.ONE
var factor_lentitud := 1.0
var lentitud_restante := 0.0
var resolver_avance: Callable
var puede_avanzar: Callable
var recarga_contacto := 0.0
var congelacion_restante := 0.0
# Una torre Glacies congela 2 s y dispara 1/s: renovando sin límite dejaría a
# las bestias inmóviles para siempre y la ronda no terminaría nunca. Por eso una
# cadena de congelaciones dura como máximo CONGELACION_MAXIMA y, al terminar,
# la bestia queda INMUNIDAD_CONGELACION segundos sin poder congelarse.
const CONGELACION_MAXIMA := 3.0
const INMUNIDAD_CONGELACION := 2.0
var congelacion_acumulada := 0.0
var inmunidad_congelacion := 0.0
var veneno_restante := 0.0
var veneno_por_segundo := 0.0
var factor_lentitud_veneno := 1.0
var efecto_movimiento := EfectoElemental.new()
var efecto_dano := EfectoElemental.new()
var cambiar_ruta: Callable
var limite_confusion := INF
var rotacion_sprite_base := 0.0

func aplicar_veneno(dano_segundo: float, factor: float, duracion: float):
	if muerto or is_queued_for_deletion() or get_parent().is_queued_for_deletion() or duracion <= 0.0:
		return
	dano_segundo = 0.0 if tipo == "venenum" else maxf(0.0, dano_segundo)
	factor = clampf(factor, 0.1, 1.0)
	if veneno_restante > 0.0 and (dano_segundo < veneno_por_segundo or factor > factor_lentitud_veneno):
		return
	veneno_restante = maxf(veneno_restante, duracion) if is_equal_approx(dano_segundo, veneno_por_segundo) and is_equal_approx(factor, factor_lentitud_veneno) else duracion
	veneno_por_segundo = dano_segundo
	factor_lentitud_veneno = factor
	queue_redraw()

func _limpiar_veneno():
	veneno_restante = 0.0
	veneno_por_segundo = 0.0
	factor_lentitud_veneno = 1.0

func _calcular_avance(delta: float) -> float:
	if congelacion_restante <= 0.0 and lentitud_restante <= 0.0 and veneno_restante <= 0.0 \
			and efecto_movimiento.elemento.is_empty() and not efecto_dano.ralentizado:
		return (velocidad + bono_ventus * TAMANO_CELDA) * delta
	# Integra cada expiración sin multiplicar ralentizaciones simultáneas.
	var cortes: Array[float] = [0.0, delta, minf(delta, congelacion_restante), minf(delta, lentitud_restante), minf(delta, veneno_restante)]
	cortes.append_array(efecto_movimiento.cortes(delta))
	if efecto_dano.ralentizado:
		cortes.append(minf(delta, efecto_dano.restante))
	cortes.sort()
	var desplazamiento := 0.0
	var rapidez := velocidad + bono_ventus * TAMANO_CELDA
	var progreso: float = (get_parent() as PathFollow2D).progress
	for i in range(cortes.size() - 1):
		var inicio := cortes[i]
		if inicio < congelacion_restante:
			continue
		var factor := factor_lentitud if inicio < lentitud_restante else 1.0
		if inicio < veneno_restante:
			factor = minf(factor, factor_lentitud_veneno)
		factor = minf(factor, efecto_dano.factor_movimiento(inicio))
		var elemental: float = efecto_movimiento.factor_movimiento(inicio)
		factor = -factor if elemental < 0.0 else minf(factor, elemental)
		desplazamiento = maxf(-progreso, desplazamiento + (cortes[i + 1] - inicio) * factor * rapidez)
	return desplazamiento

func aplicar_congelacion(duracion: float):
	if muerto or is_queued_for_deletion() or duracion <= 0.0 or inmunidad_congelacion > 0.0:
		return
	congelacion_restante = maxf(congelacion_restante, minf(duracion, CONGELACION_MAXIMA - congelacion_acumulada))
	queue_redraw()

func remover_congelacion():
	congelacion_restante = 0.0
	congelacion_acumulada = 0.0
	if efecto_movimiento.elemento == "glacies":
		efecto_movimiento.limpiar()
	queue_redraw()

# Los impactos renuevan el efecto sin multiplicar la reducción de velocidad.
# Un efecto más débil no reemplaza uno más fuerte que sigue activo.
func aplicar_lentitud(factor: float, duracion: float):
	if muerto or is_queued_for_deletion() or duracion <= 0.0:
		return
	factor = clampf(factor, 0.1, 1.0)
	if lentitud_restante > 0.0 and factor > factor_lentitud:
		return
	lentitud_restante = maxf(lentitud_restante, duracion) if is_equal_approx(factor, factor_lentitud) else duracion
	factor_lentitud = factor
	queue_redraw()

func _ready():
	add_to_group("enemigo")
	add_to_group("bestias")
	var datos: Dictionary = STATS[tipo]
	var entorno = preload("res://scripts/nivel/clima.gd")
	vida = roundi(datos["vida"][tamano] * entorno.factor_vida_bestia(clima, tipo) * factor_vida_ronda)
	vida_maxima = vida
	velocidad = datos["vel"] * TAMANO_CELDA * entorno.factor_velocidad_bestia(clima, tipo) * factor_velocidad_ronda
	escala_sprite_base = sprite.scale
	rotacion_sprite_base = sprite.rotation
	_aplicar_sprite()
	queue_redraw()

func obtener_porcentaje_vida() -> float:
	return clampf(float(vida) / float(vida_maxima), 0.0, 1.0)

func obtener_estado_combate() -> String:
	var estados: PackedStringArray = []
	if es_divisor and tipo == "natura":
		estados.append("Se divide")
	if not efecto_movimiento.elemento.is_empty():
		estados.append(efecto_movimiento.descripcion())
	if not efecto_dano.elemento.is_empty():
		estados.append(efecto_dano.descripcion())
	if tipo in ["terra", "electricitas", "glacies", "venenum"]:
		estados.append({"terra": "Terra | Bloqueo 10%", "electricitas": "Electricitas | Aura eléctrica", "glacies": "Glacies | Aura gélida", "venenum": "Venenum | Aura tóxica"}[tipo])
	if bono_ventus > 0.0:
		estados.append("Ventus +0.5")
	if congelacion_restante > 0.0:
		estados.append("Congelado")
	if veneno_restante > 0.0 and veneno_por_segundo > 0.0:
		estados.append("Veneno %.0f HP/s" % veneno_por_segundo)
	var factor_actual := factor_lentitud if lentitud_restante > 0.0 else 1.0
	if veneno_restante > 0.0:
		factor_actual = minf(factor_actual, factor_lentitud_veneno)
	if factor_actual < 1.0:
		estados.append("Lento %d%%" % roundi((1.0 - factor_actual) * 100.0))
	if detenido > 0.0:
		estados.append("Renaciendo" if tipo == "flamma" and renacio else "Detenido")
	return " | ".join(estados)

func obtener_iconos_combate() -> Array[String]:
	var estados: Array[String] = []
	if es_divisor and tipo == "natura":
		estados.append("divisor")
	if ICONO_AURA.has(tipo):
		estados.append(ICONO_AURA[tipo])
	if not efecto_movimiento.elemento.is_empty():
		var icono: String = ICONO_MOVIMIENTO[efecto_movimiento.elemento]
		if not estados.has(icono):
			estados.append(icono)
	if efecto_dano.elemento == "flamma":
		estados.append("fuego")
	elif efecto_dano.elemento == "venenum":
		estados.append("marca")
	if congelacion_restante > 0.0 and not estados.has("hielo"):
		estados.append("hielo")
	if veneno_restante > 0.0 and veneno_por_segundo > 0.0 and not estados.has("veneno"):
		estados.append("veneno")
	if lentitud_restante > 0.0 or veneno_restante > 0.0 or efecto_dano.ralentizado:
		estados.append("lento")
	if bono_ventus > 0.0:
		estados.append("viento")
	if detenido > 0.0:
		var icono := "renace" if tipo == "flamma" and renacio else "raiz"
		if not estados.has(icono):
			estados.append(icono)
	return estados

func tiene_marca_veneno() -> bool:
	return not muerto and veneno_restante > 0.0 and veneno_por_segundo > 0.0

func _draw():
	if muerto or not is_instance_valid(colision) or colision.shape == null:
		return
	var radio: float = colision.shape.radius * colision.scale.x + 5.0
	if tiene_marca_veneno():
		var escoria := Color("#b4c568a0")
		draw_arc(Vector2.ZERO, radio, 0.22 * PI, 0.78 * PI, 12, escoria, 2.5, true)
		draw_circle(Vector2(0, radio + 3.0), 2.5, escoria)
	if not efecto_movimiento.elemento.is_empty():
		draw_arc(Vector2.ZERO, radio, 0.0, TAU, 32, EfectoElemental.COLORES[efecto_movimiento.elemento], 2.0, true)
	if not efecto_dano.elemento.is_empty():
		draw_arc(Vector2.ZERO, radio + 4.0, 0.0, TAU, 32, EfectoElemental.COLORES[efecto_dano.elemento], 2.0, true)
	# La barra va justo encima del dibujo (en sprites animados, su tamaño visual).
	var alto_dibujo: float = TAMANO_VISUAL[tamano] / 2.0 if sprite.hframes > 1 else colision.shape.radius * colision.scale.y
	var y: float = -alto_dibujo - 7.0
	ICONOS.dibujar_vida(self, Vector2(0, y), 38.0, obtener_porcentaje_vida())
	ICONOS.dibujar_fila(self, obtener_iconos_combate(), Vector2(0, y - 13), 76.0)

func obtener_visual(talla: String) -> Dictionary:
	var texturas := {
		"pequeno": textura_pequeno,
		"mediano": textura_mediano,
		"grande": textura_grande,
	}
	var tex: Texture2D = texturas[talla]
	var visual := get_node("Sprite2D") as Sprite2D
	if tex != null:
		return {"textura": tex, "fotogramas": 1, "animado": false, "tinte": visual.modulate * visual.self_modulate}
	var tiras: Dictionary = {"pequeno": SPRITES_PEQUENOS, "mediano": SPRITES_MEDIANOS, "grande": SPRITES_GRANDES}[talla]
	var tira: Texture2D = tiras.get(tipo)
	if tira != null:
		@warning_ignore("integer_division")
		return {"textura": tira, "fotogramas": tira.get_width() / 32, "animado": true, "tinte": visual.self_modulate}
	return {"textura": visual.texture, "fotogramas": visual.hframes, "animado": false, "tinte": visual.modulate * visual.self_modulate}

func _aplicar_sprite():
	var visual := obtener_visual(tamano)
	var escala: Vector2 = Vector2.ONE * ESCALA[tamano]
	colision.scale = escala
	sprite.texture = visual.textura
	sprite.frame = 0
	sprite.hframes = visual.fotogramas
	if visual.animado:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = Color.WHITE
		# Las criaturas no están centradas en su fotograma de 32 px (suelen
		# ocupar la parte baja): se centran sobre el camino y se ajusta el tamaño.
		var zona := _zona_dibujo(visual.textura, visual.fotogramas)
		var cuadro := Vector2(visual.textura.get_width() / float(visual.fotogramas), visual.textura.get_height())
		sprite.scale = Vector2.ONE * TAMANO_VISUAL[tamano] / maxf(zona.size.x, zona.size.y)
		sprite.scale.x *= mirando
		sprite.offset = cuadro / 2.0 - zona.get_center()
	elif {"pequeno": textura_pequeno, "mediano": textura_mediano, "grande": textura_grande}[tamano] != null:
		sprite.scale = escala_sprite_base
	else:
		sprite.scale = escala_sprite_base * escala

# Los sprites miran a la derecha: al avanzar hacia la izquierda se reflejan.
# En tramos verticales se conserva la última orientación. Se refleja con la
# escala, así la criatura sigue centrada en el camino (el offset también gira).
var mirando := 1.0

func _orientar(desplazamiento_x: float):
	if absf(desplazamiento_x) < 0.01:
		return
	mirando = signf(desplazamiento_x)
	sprite.scale.x = absf(sprite.scale.x) * mirando

static func _zona_dibujo(textura: Texture2D, fotogramas: int) -> Rect2:
	return ZONAS_DIBUJO.get(textura.resource_path, Rect2(Vector2.ZERO, Vector2(textura.get_width() / float(fotogramas), textura.get_height())))

func _physics_process(delta: float):
	if muerto or is_queued_for_deletion() or get_parent().is_queued_for_deletion():
		return
	if get_tree().paused:
		return
	# El nivel controla pausa, derrota y victoria también para el movimiento.
	if puede_avanzar.is_valid() and not puede_avanzar.call():
		return
	if sprite.hframes > 1:
		tiempo_animacion = fposmod(tiempo_animacion + delta, DURACION_FOTOGRAMA * sprite.hframes)
		sprite.frame = int(tiempo_animacion / DURACION_FOTOGRAMA)
	recarga_contacto = maxf(0.0, recarga_contacto - delta)
	var estado_anterior := obtener_iconos_combate()
	var avance := _calcular_avance(delta)
	limite_confusion = (get_parent() as PathFollow2D).progress + _calcular_avance(minf(delta, efecto_movimiento.restante)) if efecto_movimiento.elemento == "aqua" else INF
	var interrumpido: bool = is_zero_approx(avance) and is_zero_approx(efecto_movimiento.factor_movimiento(0.0))
	var dano_periodico: float = efecto_dano.dano_periodico(delta)
	if veneno_restante > 0.0:
		dano_periodico += veneno_por_segundo * minf(delta, veneno_restante)
		veneno_restante = maxf(0.0, veneno_restante - delta)
		if veneno_restante == 0.0:
			_limpiar_veneno()
	var ya_renacio := renacio
	if dano_periodico > 0.0:
		recibir_dano(dano_periodico, false)
	if muerto or get_parent().is_queued_for_deletion() or renacio != ya_renacio:
		return
	var tiempo_congelado := minf(delta, congelacion_restante)
	inmunidad_congelacion = maxf(0.0, inmunidad_congelacion - delta)
	congelacion_acumulada += tiempo_congelado
	if congelacion_restante > 0.0 and congelacion_restante <= delta:
		inmunidad_congelacion = INMUNIDAD_CONGELACION
		congelacion_acumulada = 0.0
	congelacion_restante = maxf(0.0, congelacion_restante - delta)
	lentitud_restante = maxf(0.0, lentitud_restante - delta)
	if lentitud_restante == 0.0:
		factor_lentitud = 1.0
	if detenido > 0.0:
		detenido = maxf(0.0, detenido - delta)
		_finalizar_efecto(delta, estado_anterior)
		return
	if interrumpido or (tiempo_congelado >= delta and tiempo_congelado > 0.0):
		_finalizar_efecto(delta, estado_anterior)
		return
	var seguidor := get_parent() as PathFollow2D
	var x_antes := global_position.x
	var siguiente: float = seguidor.progress + avance
	if resolver_avance.is_valid():
		siguiente = resolver_avance.call(self, seguidor.progress, siguiente)
	seguidor.progress = maxf(0.0, siguiente)
	_orientar(global_position.x - x_antes)
	_finalizar_efecto(delta, estado_anterior)
	if seguidor.progress_ratio >= 1.0:
		muerto = true
		queue_redraw()
		llego_a_meta.emit(STATS[tipo]["dano"][tamano])
		seguidor.queue_free()

func _finalizar_efecto(delta: float, estado_anterior: Array[String]):
	var movimiento_anterior: String = efecto_movimiento.elemento
	efecto_movimiento.actualizar(delta)
	efecto_dano.actualizar(delta)
	_actualizar_visual_elemental()
	if movimiento_anterior != efecto_movimiento.elemento or estado_anterior != obtener_iconos_combate():
		queue_redraw()

func _actualizar_visual_elemental():
	var nadando: bool = efecto_movimiento.elemento == "aqua" and efecto_movimiento.nadando and efecto_movimiento.edad < 0.5
	sprite.rotation = rotacion_sprite_base + (sin(efecto_movimiento.edad * TAU * 4.0) * 0.2 if nadando else 0.0)

func recibir_proyectil(cantidad: float) -> bool:
	var extra := 1.0 if efecto_dano.elemento == "venenum" else 0.0
	return recibir_dano(cantidad + extra)

func _tirada_defensa() -> float:
	return randf()

func recibir_dano(cantidad: float, es_impacto: bool = true) -> bool:
	if muerto or is_queued_for_deletion() or get_parent().is_queued_for_deletion():
		return false
	if cantidad <= 0.0:
		return false
	if tipo == "terra" and es_impacto and _tirada_defensa() < 0.1:
		return false
	var aplicado := minf(vida, cantidad)
	vida -= aplicado
	dano_recibido.emit(aplicado, not es_impacto)
	if vida <= 0:
		_morir()
	queue_redraw()
	return true

func _morir():
	_limpiar_veneno()
	efecto_movimiento.limpiar()
	efecto_dano.limpiar()
	_actualizar_visual_elemental()
	# Flamma renace una vez, en el mismo punto, y se queda 3 s quieta
	if tipo == "flamma" and not renacio:
		renacio = true
		vida = vida_maxima
		detenido = 3.0
		return
	muerto = true
	if tipo == "natura" and es_divisor:
		invocar_copia.emit(tipo, tamano, (get_parent() as PathFollow2D).progress)
	get_parent().queue_free()

func destruir_por_entorno():
	if muerto or is_queued_for_deletion() or get_parent().is_queued_for_deletion():
		return
	var aplicado := vida
	vida = 0.0
	dano_recibido.emit(aplicado, false)
	muerto = true
	_limpiar_veneno()
	efecto_movimiento.limpiar()
	efecto_dano.limpiar()
	queue_redraw()
	get_parent().queue_free()

func bendecir_ventus():
	# El documento no define acumulación: renovar la bendición conserva +0.5.
	bono_ventus = 0.5
	queue_redraw()

func _tirada_natacion() -> float:
	return randf()

func aplicar_ataque_elemental(elemento: String, dano: float, ralentizar_venenum: bool = false) -> bool:
	if muerto or is_queued_for_deletion() or get_parent().is_queued_for_deletion():
		return false
	elemento = elemento.to_lower()
	if not EfectoElemental.DURACIONES.has(elemento):
		return false
	var inmunidades := {"natura": ["flamma", "venenum"], "flamma": ["flamma", "aqua"], "aqua": ["aqua"], "terra": ["terra"], "electricitas": ["electricitas"], "glacies": ["glacies"], "venenum": ["venenum"]}
	if tipo in inmunidades[elemento]:
		return false
	var multiplicador := 1.0
	if (elemento == "flamma" and tipo == "glacies") or (elemento == "aqua" and tipo == "flamma") or (elemento == "glacies" and tipo in ["flamma", "aqua"]):
		multiplicador = 2.0
	var dano_final := vida if elemento == "venenum" and tipo == "natura" and tamano == "pequeno" else dano * multiplicador
	recibir_dano(dano_final)
	if muerto or get_parent().is_queued_for_deletion():
		return true
	var efecto := efecto_dano if elemento in ["flamma", "venenum"] else efecto_movimiento
	efecto.aplicar(elemento, ralentizar_venenum, elemento == "aqua" and _tirada_natacion() < 0.5)
	if elemento == "aqua" and cambiar_ruta.is_valid():
		cambiar_ruta.call(self)
	_actualizar_visual_elemental()
	queue_redraw()
	return true

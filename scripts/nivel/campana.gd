extends RefCounted

const ESCENAS := [
	"res://escenas/escenas_niveles/nivel_0.tscn", "res://escenas/escenas_niveles/nivel_1.tscn",
	"res://escenas/escenas_niveles/nivel_2.tscn", "res://escenas/escenas_niveles/nivel_3.tscn",
	"res://escenas/escenas_niveles/nivel_4.tscn", "res://escenas/escenas_niveles/nivel_5.tscn",
	"res://escenas/escenas_niveles/nivel_6.tscn", "res://escenas/escenas_niveles/nivel_7.tscn",
]

# Trazado de los laboratorios de mecánicas (demo/), que no son campaña.
const RUTA_LABORATORIO := [
	Vector2i(0, 4), Vector2i(26, 4), Vector2i(26, 7), Vector2i(3, 7), Vector2i(3, 10),
	Vector2i(26, 10), Vector2i(26, 13), Vector2i(3, 13), Vector2i(3, 15), Vector2i(2, 15),
]
const MADRE_LABORATORIO := Vector2i(1, 15)
const POZO_LABORATORIO := Vector2i(14, 8)
# Usados por los laboratorios de mecánicas.
const ATAJO_FLAMMA := {"tipo": "flamma", "tramo": [Vector2i(26, 7), Vector2i(26, 13)], "salidas": [Vector2i(26, 10)], "color": Color(1.0, 0.55, 0.23)}
const ATAJO_ELECTRICITAS := {"tipo": "electricitas", "tramo": [Vector2i(18, 7), Vector2i(18, 10)], "color": Color(1.0, 0.92, 0.42)}
const POZAS_RADIACION := [Vector2i(7, 5), Vector2i(8, 5), Vector2i(19, 9), Vector2i(20, 9)]

const DESAFIOS := [
	{3: {"natura:mediano:divisor": 1, "natura:pequeno": 2}},
	{3: {"flamma:mediano": 1, "aqua:mediano": 1}},
	{3: {"terra:mediano": 1, "aqua:mediano": 1}},
	{4: {"electricitas:mediano": 1, "flamma:mediano": 2}},
	{3: {"glacies:mediano": 1, "electricitas:mediano": 1}},
	{3: {"venenum:mediano": 1, "flamma:mediano": 1}},
	{3: {"terra:mediano": 1, "aqua:mediano": 2}},
	{3: {"electricitas:grande": 1, "glacies:mediano": 1}},
]

# Un mapa propio por nivel (índice = nivel). Rutas en casillas, tramos rectos;
# los atajos unen dos casillas del camino principal en orden de marcha.
# Diseñados y validados con las mismas reglas que _validar_configuracion.
const MAPAS := [
	{
		# 1 Primeras raíces: S corta y legible
		"ruta": [
			Vector2i(0, 5), Vector2i(22, 5), Vector2i(22, 9), Vector2i(6, 9), Vector2i(6, 13),
			Vector2i(26, 13), Vector2i(26, 15),
		],
		"madre": Vector2i(27, 15), "pozo": Vector2i(14, 11),
		"secano": [
			Vector2i(20, 6), Vector2i(20, 4), Vector2i(18, 6), Vector2i(18, 4), Vector2i(16, 6), Vector2i(16, 4), Vector2i(14, 6), Vector2i(21, 8),
			Vector2i(8, 10), Vector2i(23, 8), Vector2i(21, 10), Vector2i(19, 10), Vector2i(19, 8), Vector2i(17, 10), Vector2i(24, 14), Vector2i(8, 12),
			Vector2i(25, 12), Vector2i(23, 12), Vector2i(22, 14), Vector2i(21, 12),
		],
	},
	{
		# 2 Agua y fuego: espiral hacia dentro, atajo de fuego
		"ruta": [
			Vector2i(0, 4), Vector2i(26, 4), Vector2i(26, 15), Vector2i(3, 15), Vector2i(3, 7),
			Vector2i(22, 7), Vector2i(22, 12), Vector2i(8, 12),
		],
		"madre": Vector2i(7, 12), "pozo": Vector2i(15, 10),
		"atajos": [{"tipo": "flamma", "tramo": [Vector2i(26, 8), Vector2i(22, 8)], "color": Color(1.0, 0.55, 0.23)}],
		"secano": [
			Vector2i(25, 6), Vector2i(21, 5), Vector2i(19, 5), Vector2i(17, 5), Vector2i(15, 5), Vector2i(13, 5), Vector2i(11, 5), Vector2i(9, 5),
			Vector2i(24, 14), Vector2i(5, 14), Vector2i(4, 9), Vector2i(21, 14), Vector2i(19, 14), Vector2i(17, 14), Vector2i(15, 14), Vector2i(21, 11),
			Vector2i(21, 9), Vector2i(13, 13), Vector2i(11, 13), Vector2i(23, 11), Vector2i(23, 9), Vector2i(19, 11),
		],
		"agua": [
			Vector2i(12, 10), Vector2i(18, 10), Vector2i(5, 12),
		],
	},
	{
		# 3 La muralla: peine vertical, Terra en los dientes
		"ruta": [
			Vector2i(2, 3), Vector2i(2, 14), Vector2i(9, 14), Vector2i(9, 5), Vector2i(15, 5),
			Vector2i(15, 14), Vector2i(22, 14), Vector2i(22, 5), Vector2i(27, 5), Vector2i(27, 12),
		],
		"madre": Vector2i(27, 13), "pozo": Vector2i(12, 10),
		"secano": [
			Vector2i(8, 13), Vector2i(4, 13), Vector2i(10, 13), Vector2i(8, 15), Vector2i(6, 15), Vector2i(6, 13), Vector2i(4, 15), Vector2i(3, 11),
			Vector2i(17, 13), Vector2i(14, 7), Vector2i(11, 6), Vector2i(17, 15), Vector2i(16, 11), Vector2i(16, 9), Vector2i(16, 7), Vector2i(26, 7),
			Vector2i(24, 6), Vector2i(21, 12), Vector2i(28, 10), Vector2i(28, 8), Vector2i(28, 6), Vector2i(26, 10),
		],
		"terra": [
			Vector2i(2, 9), Vector2i(9, 9), Vector2i(15, 10), Vector2i(22, 9),
		],
	},
	{
		# 4 Cielo dividido: caracol con atajo de fuego
		"ruta": [
			Vector2i(0, 9), Vector2i(6, 9), Vector2i(6, 4), Vector2i(24, 4), Vector2i(24, 15),
			Vector2i(10, 15), Vector2i(10, 11), Vector2i(20, 11), Vector2i(20, 7), Vector2i(12, 7),
		],
		"madre": Vector2i(11, 7), "pozo": Vector2i(15, 9),
		"atajos": [{"tipo": "flamma", "tramo": [Vector2i(24, 7), Vector2i(20, 7)], "color": Color(1.0, 0.55, 0.23)}],
		"secano": [
			Vector2i(8, 5), Vector2i(5, 8), Vector2i(19, 5), Vector2i(17, 5), Vector2i(15, 5), Vector2i(13, 5), Vector2i(11, 5), Vector2i(19, 3),
			Vector2i(23, 14), Vector2i(23, 6), Vector2i(25, 14), Vector2i(25, 12), Vector2i(25, 10), Vector2i(25, 8), Vector2i(25, 6), Vector2i(19, 9),
			Vector2i(11, 13), Vector2i(17, 9), Vector2i(14, 9), Vector2i(21, 10), Vector2i(21, 8), Vector2i(19, 12),
		],
		"terra": [
			Vector2i(6, 6), Vector2i(24, 12), Vector2i(10, 13),
		],
		"agua": [
			Vector2i(8, 6), Vector2i(17, 13),
		],
	},
	{
		# 5 Corazón volcánico: almenas entre géiseres
		"ruta": [
			Vector2i(0, 13), Vector2i(8, 13), Vector2i(8, 5), Vector2i(14, 5), Vector2i(14, 13),
			Vector2i(20, 13), Vector2i(20, 5), Vector2i(28, 5), Vector2i(28, 10),
		],
		"madre": Vector2i(28, 11), "pozo": Vector2i(24, 9),
		"secano": [
			Vector2i(9, 7), Vector2i(7, 12), Vector2i(9, 12), Vector2i(9, 10), Vector2i(7, 14), Vector2i(7, 10), Vector2i(7, 8), Vector2i(7, 6),
			Vector2i(16, 12), Vector2i(13, 7), Vector2i(18, 12), Vector2i(19, 14), Vector2i(17, 14), Vector2i(15, 14), Vector2i(15, 10), Vector2i(27, 7),
			Vector2i(22, 6), Vector2i(29, 8), Vector2i(29, 6), Vector2i(25, 6), Vector2i(19, 10), Vector2i(25, 4),
		],
		"terra": [
			Vector2i(8, 9), Vector2i(20, 9),
		],
		"geiseres": [
			Vector2i(9, 9), Vector2i(19, 9),
		],
	},
	{
		# 6 El bosque helado: escalera vertical, Terra solo en puestos
		"ruta": [
			Vector2i(4, 3), Vector2i(4, 12), Vector2i(12, 12), Vector2i(12, 6), Vector2i(19, 6),
			Vector2i(19, 15), Vector2i(26, 15), Vector2i(26, 4),
		],
		"madre": Vector2i(27, 4), "pozo": Vector2i(16, 10),
		"secano": [
			Vector2i(6, 11), Vector2i(10, 11), Vector2i(11, 13), Vector2i(9, 13), Vector2i(8, 11), Vector2i(7, 13), Vector2i(5, 13), Vector2i(5, 9),
			Vector2i(18, 8), Vector2i(14, 7), Vector2i(20, 11), Vector2i(20, 9), Vector2i(20, 7), Vector2i(18, 11), Vector2i(18, 5), Vector2i(25, 14),
			Vector2i(21, 14), Vector2i(27, 14), Vector2i(27, 12), Vector2i(27, 10), Vector2i(27, 8), Vector2i(27, 6),
		],
		"terra": [
			Vector2i(4, 8), Vector2i(19, 11), Vector2i(26, 9),
		],
		"terra_solo_puestos": true,
	},
	{
		# 7 El desfiladero: columnas profundas para el derrumbe
		"ruta": [
			Vector2i(0, 4), Vector2i(5, 4), Vector2i(5, 15), Vector2i(13, 15), Vector2i(13, 8),
			Vector2i(20, 8), Vector2i(20, 15), Vector2i(27, 15), Vector2i(27, 6),
		],
		"madre": Vector2i(27, 5), "pozo": Vector2i(16, 12),
		"secano": [
			Vector2i(6, 14), Vector2i(4, 6), Vector2i(6, 16), Vector2i(6, 12), Vector2i(6, 10), Vector2i(6, 8), Vector2i(6, 6), Vector2i(4, 14),
			Vector2i(18, 9), Vector2i(15, 9), Vector2i(12, 14), Vector2i(19, 7), Vector2i(17, 7), Vector2i(15, 7), Vector2i(14, 14), Vector2i(26, 14),
			Vector2i(22, 14), Vector2i(28, 14), Vector2i(28, 12), Vector2i(28, 10), Vector2i(28, 8), Vector2i(26, 16),
		],
		"terra": [
			Vector2i(5, 9), Vector2i(13, 11), Vector2i(20, 11), Vector2i(27, 10),
		],
	},
	{
		# 8 El último brote: tres columnas y dos atajos
		"ruta": [
			Vector2i(0, 15), Vector2i(5, 15), Vector2i(5, 4), Vector2i(14, 4), Vector2i(14, 15),
			Vector2i(23, 15), Vector2i(23, 4), Vector2i(28, 4), Vector2i(28, 10),
		],
		"madre": Vector2i(28, 11), "pozo": Vector2i(18, 11),
		"atajos": [{"tipo": "flamma", "tramo": [Vector2i(5, 10), Vector2i(14, 10)], "color": Color(1.0, 0.55, 0.23)}, {"tipo": "electricitas", "tramo": [Vector2i(14, 8), Vector2i(23, 8)], "color": Color(1.0, 0.92, 0.42)}],
		"secano": [
			Vector2i(7, 5), Vector2i(4, 14), Vector2i(8, 3), Vector2i(6, 14), Vector2i(6, 12), Vector2i(6, 9), Vector2i(6, 7), Vector2i(6, 3),
			Vector2i(16, 14), Vector2i(13, 6), Vector2i(20, 16), Vector2i(20, 14), Vector2i(18, 16), Vector2i(18, 14), Vector2i(16, 16), Vector2i(15, 12),
			Vector2i(27, 6), Vector2i(25, 5), Vector2i(22, 13), Vector2i(29, 8), Vector2i(29, 6), Vector2i(27, 8), Vector2i(27, 3), Vector2i(25, 3),
		],
		"terra": [
			Vector2i(13, 10), Vector2i(22, 8), Vector2i(23, 12),
		],
		"agua": [
			Vector2i(9, 6), Vector2i(10, 13), Vector2i(19, 6), Vector2i(20, 13),
		],
	},
]

# Música de cada nivel. Para cambiar una canción basta con reemplazar el
# archivo (o cambiar aquí la ruta); se reproduce en bucle.
const MUSICA := [
	"res://audios/nivel_musica/nivel_0/Forest 03.ogg",
	"res://audios/nivel_musica/nivel_1/Beach_01.ogg",
	"res://audios/nivel_musica/nivel_2/Swamp 01.ogg",
	"res://audios/nivel_musica/nivel_3/welcome_to_com_mecha.mp3",
	"res://audios/nivel_musica/nivel_4/Desert 01.ogg",
	"res://audios/nivel_musica/nivel_5/a_wintertale.mp3",
	"res://audios/nivel_musica/nivel_6/lasso_lady.ogg",
	"res://audios/nivel_musica/nivel_7/song21.mp3",
]

static func musica_para_nivel(numero: int) -> AudioStream:
	var ruta: String = MUSICA[clampi(numero, 0, MUSICA.size() - 1)]
	var cancion := load(ruta) as AudioStream if ResourceLoader.exists(ruta) else null
	if cancion != null and "loop" in cancion:
		cancion.loop = true
	return cancion

const ETAPAS := [
	{
		"nombre": "Primeras raíces", "clima": "despejado", "agua": 3,
		"consejo": "Planta Natura en los cuadros marcados. Elige los que cubren varios tramos y mejora tus árboles cuando se agote el espacio.",
		"plantas": [1, 2], "ataques": [1, 2], "intervalos": [3.0, 2.8, 2.6, 2.4, 2.2],
		"rondas": [{"natura:pequeno": 4}, {"natura:pequeno": 4, "natura:mediano:divisor": 1},
			{"natura:pequeno": 2, "natura:pequeno:divisor": 1, "natura:mediano": 2},
			{"natura:mediano": 2, "natura:mediano:divisor": 1, "natura:grande": 1},
			{"natura:mediano": 1, "natura:mediano:divisor": 1, "natura:grande": 2}],
	},
	{
		"nombre": "Agua y fuego", "clima": "lluvia", "agua": 3,
		"consejo": "Aqua produce agua en casillas azules. Combina Natura y Flamma: las bestias Aqua son inmunes al fuego.",
		"plantas": [3], "ataques": [3], "intervalos": [3.0, 2.8, 2.5, 2.3, 2.1],
		"rondas": [{"natura:pequeno": 4, "flamma:pequeno": 2},
			[{"natura:pequeno": 3, "natura:pequeno:divisor": 1}, {"flamma:pequeno": 2}, {"aqua:pequeno": 2}],
			[{"natura:mediano": 2}, {"flamma:pequeno": 2, "aqua:pequeno": 2}],
			{"natura:mediano": 2, "flamma:mediano": 1, "aqua:mediano": 1},
			{"natura:grande:divisor": 1, "flamma:mediano": 2, "aqua:mediano": 2}],
	},
	{
		"nombre": "La muralla", "clima": "despejado", "agua": 8,
		"consejo": "Planta Terra sobre el camino seco para ganar tiempo. Las bestias Terra pueden bloquear impactos; Aqua atraviesa las barreras.",
		"plantas": [4], "ataques": [4], "intervalos": [3.0, 2.7, 2.3, 2.0, 1.9],
		"rondas": [[{"terra:pequeno": 2}, {"natura:pequeno": 4}],
			{"natura:mediano": 2, "terra:pequeno": 3},
			[{"terra:mediano": 1, "aqua:pequeno": 2}, {"terra:mediano": 1, "aqua:pequeno": 2}],
			[{"terra:mediano": 2}, {"flamma:mediano": 2}],
			{"terra:grande": 1, "natura:grande": 2, "aqua:mediano": 2}],
	},
	{
		"nombre": "Cielo dividido", "clima": "tormenta", "agua": 10,
		"consejo": "Electricitas encadena enemigos y resiste los rayos. Su daño mejora con la tormenta; evita agrupar árboles junto a bestias eléctricas.",
		"plantas": [5], "ataques": [5], "intervalos": [2.8, 2.6, 2.4, 2.1, 1.9],
		"rondas": [{"aqua:pequeno": 4, "electricitas:pequeno": 2}, {"natura:mediano": 2, "electricitas:pequeno": 3},
			[{"electricitas:mediano": 1, "flamma:pequeno": 2}, {"electricitas:mediano": 1, "flamma:pequeno": 2, "aqua:pequeno": 1}],
			[{"terra:mediano": 2}, {"electricitas:mediano": 3}],
			{"electricitas:grande": 1, "aqua:grande": 2, "flamma:mediano": 2}],
	},
	{
		"nombre": "Corazón volcánico", "clima": "volcan", "agua": 12,
		"consejo": "Flamma resiste géiseres y erupciones. Los géiseres dañan y aceleran a sus vecinos; Glacies puede frenar a los grupos.",
		"plantas": [6], "ataques": [6], "intervalos": [2.8, 2.6, 2.3, 2.1, 1.9],
		"rondas": [{"glacies:pequeno": 4, "natura:pequeno": 3},
			[{"terra:pequeno": 3}, {"glacies:mediano": 2}],
			{"glacies:mediano": 3, "electricitas:pequeno": 3}, {"glacies:grande": 1, "flamma:mediano": 3},
			[{"terra:mediano": 2}, {"glacies:grande": 2}, {"aqua:mediano": 2}]],
	},
	{
		"nombre": "El bosque helado", "clima": "ventisca", "agua": 14,
		"consejo": "Terra solo se planta en los tres puestos marcados. Combina Flamma y Glacies y guarda una defensa para el último tramo.",
		"plantas": [], "ataques": [], "intervalos": [2.7, 2.5, 1.82, 1.77, 1.71],
		"rondas": [{"glacies:pequeno": 3, "venenum:pequeno": 2}, {"glacies:mediano": 2, "venenum:pequeno": 3},
			[{"venenum:mediano": 1, "flamma:mediano": 1, "glacies:pequeno": 1}, {"venenum:mediano": 1, "flamma:mediano": 1}],
			{"glacies:grande": 1, "venenum:mediano": 3, "aqua:mediano": 2},
			[{"glacies:grande": 2}, {"venenum:grande": 1}, {"flamma:grande": 1}]],
	},
	{
		"nombre": "El desfiladero", "clima": "derrumbe", "agua": 16,
		"consejo": "Terra detiene de 3 a 5 rocas por columna según su tamaño. Coloca tus atacantes detrás de la barrera y repón las defensas que caigan.",
		"plantas": [], "ataques": [], "intervalos": [2.6, 2.4, 2.2, 2.0, 1.8],
		"rondas": [[{"terra:pequeno": 3}, {"natura:mediano": 2}],
			{"electricitas:mediano": 2, "aqua:mediano": 3},
			[{"terra:mediano": 2}, {"glacies:mediano": 2}, {"venenum:pequeno": 2}],
			{"flamma:grande": 1, "terra:grande": 1, "venenum:mediano": 2},
			{"terra:grande": 2, "electricitas:grande": 1, "glacies:grande": 1, "aqua:grande": 1}],
	},
	{
		"nombre": "El último brote", "clima": "radiacion", "agua": 24,
		"consejo": "Aqua abastece el pozo desde las pozas azules. Bloquea los atajos con Terra y combina Flamma y Electricitas contra grupos, Glacies y Venenum para frenarlos y Natura para cubrir huecos.",
		"consejos_ronda": [
			"Aqua produce agua y protege a sus vecinos del pulso. Natura cubre el primer tramo con poca inversión.",
			"Flamma golpea a grupos y protege del aura gélida. Glacies frena a las bestias que sobreviven.",
			"Terra puede bloquear el atajo eléctrico. Coloca Venenum detrás para ralentizar a las bestias blindadas.",
			"Aqua atraviesa las barreras de Terra. Congélalas con Glacies y encadena al grupo con Electricitas.",
			"Venenum resiste la radiación y cubre varios carriles. Refuerza el atajo de Flamma antes de que lleguen los grandes.",
		],
		"plantas": [], "ataques": [], "intervalos": [1.25, 1.1, 1.6, 1.0, 1.4],
		"rondas": [
			{"natura:pequeno": 7, "natura:pequeno:divisor": 1, "aqua:pequeno": 3},
			{"flamma:pequeno": 4, "glacies:pequeno": 4, "natura:mediano": 2},
			[{"terra:mediano": 2}, {"venenum:mediano": 2}, {"electricitas:mediano": 3}],
			[{"glacies:mediano": 1, "aqua:mediano": 3, "electricitas:mediano": 2}, {"glacies:mediano": 1, "aqua:mediano": 3, "electricitas:mediano": 2}],
			[{"terra:grande": 1, "flamma:grande": 1, "electricitas:mediano": 2, "aqua:mediano": 1},
				{"venenum:grande": 1, "flamma:mediano": 2, "electricitas:grande": 1, "glacies:mediano": 2, "aqua:mediano": 1}],
		],
	},
]

static func disponibles_para_nivel(numero: int) -> Dictionary:
	var plantas: Array = [0]
	var ataques: Array = [0]
	for i in clampi(numero, 0, ETAPAS.size()):
		for id in ETAPAS[i].plantas:
			if not plantas.has(id): plantas.append(id)
		for id in ETAPAS[i].ataques:
			if not ataques.has(id): ataques.append(id)
	plantas.sort()
	ataques.sort()
	return {"plantas": plantas, "ataques": ataques}

static func configurar_progreso(nivel, numero: int):
	var datos: Dictionary = ETAPAS[numero]
	var mapa: Dictionary = MAPAS[numero]
	nivel.puntos_ruta = mapa.ruta.duplicate()
	nivel.celda_arbol_madre = mapa.madre
	nivel.celda_pozo = mapa.pozo
	nivel.rutas_adicionales = mapa.get("atajos", []).duplicate(true)
	nivel.celdas_geiser.assign(mapa.get("geiseres", []))
	nivel.limitar_plantado = true
	nivel.parcelas_secano.assign(mapa.secano)
	nivel.puestos_terra.assign(mapa.get("terra", []))
	# En la campaña, Terra solo se planta en sus puestos marcados.
	nivel.terra_solo_puestos = true
	nivel.celdas_inundadas.assign(mapa.get("agua", []))
	nivel.titulo_nivel = datos.nombre
	nivel.consejo_nivel = datos.consejo
	nivel.consejos_ronda.assign(datos.get("consejos_ronda", []))
	nivel.gotas_iniciales = datos.agua
	nivel.desbloqueos.assign(datos.plantas)
	nivel.desbloqueos_ataques.assign(datos.ataques)
	nivel.intervalos_spawn.assign(datos.intervalos)
	nivel.rondas = datos.rondas.duplicate(true)
	nivel.desafios_ronda = DESAFIOS[numero].duplicate(true)

# Nature Arises: crítica de diseño

29 de noviembre de 2026 · rama `fix/auditoria-2026-11` · Godot 4.7.2

Esta es una crítica dura a propósito. Separo lo **medido** (simulaciones y
capturas reales) de lo que es **opinión de diseño**. Las capturas están en
[`docs/capturas_review/`](capturas_review/).

## Veredicto

La base técnica es sólida y el arte del menú es bueno. Como juego, en cambio,
**no plantea un desafío**: el plan de referencia termina los 8 niveles sin
recibir un solo golpe. Los mapas se repiten. Las casillas para plantar son
tan pocas que cada nivel queda como un puzle con una única solución, y el
HUD ocupa más pantalla que la información que da. Hoy es una buena demo
técnica de elementos, no un tower defense que obligue a pensar.

---

## 1. Dificultad: no existe (medido)

Simulé la campaña completa (`tests/simulate_campaign.gd`, x8, semilla 20261102)
con cinco estrategias:

| Estrategia | Niveles ganados | Vida del Árbol Madre |
|---|---|---|
| Plan de referencia | 8/8 | **20/20 en todos**, 0 fugas |
| Plan + desafíos opcionales | 8/8 | **20/20 en todos**, 0 fugas |
| Solo árboles, sin hechizos | 7/8 (el nivel 6 no termina) | 14–20 |
| Solo hechizos, sin árboles | 4/8 | 1–16 |
| Sin defensa | 0/8 | muere en la ronda 2–3 |

Problemas que se desprenden de esto:

- **La vida del Árbol Madre no cuenta para nada.** Jugando con un mínimo de
  cuidado nunca baja de 20. Si la condición de derrota nunca entra en juego,
  no hay tensión.
- **Los desafíos opcionales no son un desafío.** Aceptarlos todos deja el
  resultado igual (20/20) y además da agua extra. Es una recompensa gratis.
- **La curva de dificultad está invertida para los hechizos.** Sin plantar
  nada se pierden los niveles 1 a 3 y se ganan del 4 al 7. Con más poderes
  desbloqueados, los niveles tardíos resultan *más fáciles* de aguantar solo
  con hechizos que los primeros.
- **Los hechizos son demasiado fuertes y piden demasiadas pulsaciones.** El
  bot de referencia lanza entre 34 y 97 hechizos por nivel. Un jugador que
  quiera ganar como el bot tiene que spamear del 1 al 7 sin parar: es
  micro, no estrategia.
- **Sobra agua.** En la estrategia solo de hechizos acaban con 50–100 gotas
  sin gastar, porque el pozo produce sin límite útil. La economía apenas
  obliga a elegir.

**Qué haría:** subir la presión en lugar de bajar la vida (más bestias por
ronda y rondas de 8–10 en lugar de 5). Que los desafíos cambien la ronda de
verdad (doble de bestias, o una "élite" con su propia resistencia). Recargas
largas en los hechizos, del orden de 20–40 s, para que cada uso sea una
decisión. Un tope de almacenamiento en el pozo.

## 2. Bloqueo en «El bosque helado» (CORREGIDO)

> **Actualización:** la causa era la congelación de Glacies. La torre congela
> 2 s y dispara 1/s, así que renovaba la congelación sin fin: las bestias quedaban
> inmóviles sin morir y la ronda no terminaba. Ahora una cadena de congelaciones
> dura como máximo 3 s y después la bestia queda 2 s inmune
> (`espiritu.gd`, con prueba en `test_glacies.gd`). Los niveles 6 a 8 dependían
> de ese bloqueo y se recalibraron. El nivel 7 es muy sensible: con un 5 % más
> de vida ya se pierde, así que quedó en el ajuste seguro (gana 20/20).

Texto original:

Con solo árboles (`--towers-only`), el nivel 6 llegó al límite de 900 s en
la ronda 5 sin ganar ni perder (HP 20, 9 árboles perdidos). Lo más probable
es que unas bestias queden detenidas indefinidamente entre la barrera de
Terra y la ventisca. Si es así, un jugador real se encuentra **una ronda que
nunca termina**. Hay que reproducirlo antes de dar nada por cerrado. Como
red de seguridad, añadiría un tiempo máximo por ronda o daño por estar
bloqueado.

## 3. Diseño de niveles

> **Actualización:** cada nivel tiene ahora su propio mapa (`campana.MAPAS`), con
> entre 20 y 24 casillas en lugar de 10–12, repartidas entre el inicio, el medio
> y el final del recorrido. Capturas en [`docs/mapas/`](mapas/).
>
> | Nivel | Forma | Camino | Detalle |
> |---|---|---|---|
> | 1 Primeras raíces | S corta | 69 | Sin atajos, tutorial |
> | 2 Agua y fuego | Espiral hacia dentro | 107 | Atajo de fuego, pozas en el centro |
> | 3 La muralla | Peine vertical | 71 | Terra en los dientes |
> | 4 Cielo dividido | Caracol | 81 | Atajo de fuego hacia el centro |
> | 5 Corazón volcánico | Almenas | 58 | Géiseres junto al camino con casilla de riesgo |
> | 6 El bosque helado | Escalera | 58 | Terra solo en tres puestos, uno por tercio |
> | 7 El desfiladero | Columnas profundas | 62 | Tres columnas para el derrumbe |
> | 8 El último brote | Tres columnas | 68 | Atajos de fuego y rayo, Terra a la salida de cada atajo |
>
> Los laboratorios de `demo/` conservan su trazado antiguo (`RUTA_LABORATORIO`).
> Sigue pendiente: varias entradas reales (el motor solo admite una ruta principal
> más atajos por elemento) y rondas más largas.

Texto original:

- **Solo hay dos recorridos para 8 niveles.** `campana.gd` define
  `RUTA_HORIZONTAL` y `RUTA_VERTICAL`, y todos los niveles reutilizan uno u
  otro (serpentín de izquierda a derecha o de arriba abajo). Lo único que
  cambia es la paleta, el clima y las casillas. Al tercer nivel el jugador ya
  lo ha visto todo. Faltan bifurcaciones, cruces, varias entradas, caminos
  cortos que obliguen a defender cerca y mapas abiertos.
- **Hay entre 10 y 12 casillas de plantado por nivel en un tablero de 30x17.**
  El 95 % del mapa es decorado. Con tan pocas casillas, la colocación es casi
  un puzle de solución única: el simulador usa *exactamente* esas casillas
  porque prácticamente no hay alternativas. Se pierde el placer central del
  género, que es decidir *dónde*.
- **Hay muy pocas bestias.** La primera ronda trae 4 y el nivel más grande
  ronda la docena por oleada. Con caminos tan largos, la pantalla parece
  vacía (ver `nivel_1_combate.png`).
- **Cada nivel tiene 5 rondas.** Un nivel dura 1,5–6 minutos y la campaña
  entera cabe en menos de media hora. Las mecánicas de cada elemento se
  presentan y se abandonan antes de poder dominarlas.
- **Los atajos y los climas son buenas ideas, pero se explican poco.** En el
  nivel 8 los atajos se marcan con una «E» y una «F» diminutas
  (`nivel_8_inicio.png`). No se entiende qué son sin leer el consejo.

## 4. Mecánicas

> **Actualización tras revisarlo con el código:**
> - **Terra (corregido):** ahora detiene 3, 4 o 5 rocas según su tamaño, así que
>   mejorarlo también sirve en el derrumbe (`arbol.ROCAS_TERRA`).
> - **Venenum frente a Flamma (no era un problema):** Venenum cuesta 10/12/14
>   gotas frente a 3/4/5. Por gota invertida, Flamma rinde más en área.
> - **Aqua (no era un problema):** sus 100 de vida fijos son deliberados (las
>   pruebas lo fijan): es un árbol económico frágil, y mejorarlo duplica o
>   triplica el agua que produce.
> - **«Sin poza» (se mantiene):** el botón ya explica por qué no se puede plantar.
> - Sigue abierto: demasiados elementos para 8 niveles, y que mejorar cure la
>   vida del árbol por completo, lo que favorece mejorar frente a diversificar.

Texto original:

- **Siete elementos con «piedra-papel-tijera» es demasiado para 8 niveles.**
  Se desbloquea casi un elemento por nivel y cada uno trae inmunidades y
  excepciones: Aqua es inmune al fuego, Terra bloquea, Aqua atraviesa a Terra,
  Venenum es inmune a la radiación… Sin tiempo para asentarlas, se convierten
  en reglas que hay que memorizar, no en decisiones.
- **Los árboles están desequilibrados (según `arbol.gd`):**
  - Venenum tiene 500–1000 de vida, 4–6 de radio y además ralentiza: es
    mejor que Flamma (250–800 de vida, 2–4 de radio) en casi todo.
  - Aqua tiene 100 de vida en los tres tamaños, así que mejorarla no la hace
    más resistente.
  - Terra tiene 1000–3000 de vida sin atacar. El simulador evita mejorarla a
    propósito («preserve the three-hit rock shield»), lo que indica que la
    mejora puede ser contraproducente.
- **Aqua aparece como «Sin poza» en los niveles sin agua** (`nivel_5_combate.png`):
  se ofrece una torre que no se puede usar. Mejor ocultarla o explicar dónde sirve.
- **Mejorar casi siempre gana a diversificar.** Con tan pocas casillas, la
  estrategia dominante es llenarlas y subir tamaños. No hay una decisión
  real entre construir y mejorar.

## 5. UI / HUD

> **Actualización:**
> - La franja superior desaparece. La previa de la ronda y los avisos de clima
>   pasan a un bloque «RONDA» de la barra inferior, que durante el combate
>   muestra «Quedan N bestias». El tablero pasa de 1460 a 1616 px de ancho.
> - El tablero sí estaba centrado; lo que lo limitaba era la altura.
> - Las bestias se dibujan un 40 % más grandes (la colisión no cambia).
> - Los huecos bloqueados ya no se muestran: no hay muro de candados.
> - Los atajos se marcan con un medallón del elemento en lugar de «E»/«F».
> - Ajustes: porcentajes con el mismo formato, misma fuente en todas las filas,
>   teclas, ratón y mando en español, y «HUD de depuración» oculto fuera de
>   las versiones de desarrollo. El fondo del menú cubre toda la pantalla.
> - El título cortado del nivel 5 ya no aparece tras quitar la franja.
> - Pendiente: los atajos F1–F7 / 1–7 (cambiarlos afecta a los controles
>   guardados y conviene decidirlo) y barras de vida de las bestias más legibles.

Texto original:

Lo que funciona: la tipografía pixel es coherente, la barra superior es
legible y la vista previa de la ronda con iconos está bien.

Problemas, de mayor a menor:

1. **El HUD se come la pantalla.** Barra superior más franja «Próxima ronda»
   más barra inferior suman unos 370 de 1080 px. Durante el combate la franja
   «Próxima ronda» queda **vacía** (`nivel_1_combate.png`): unos 70 px muertos.
   El tablero acaba en una ventana de unos 1460x690.
2. **El tablero no está centrado.** Hay unos 230 px negros a la izquierda y
   una franja decorativa cortada a la derecha.
3. **Las bestias son diminutas.** Ocupan unos 20 px sobre casillas de unos
   48 px, con barras de vida de 2 px, así que no se distingue de qué
   elemento es cada una. En un juego de contraataques elementales, *leer el
   tipo de enemigo es lo principal*.
4. **Muro de candados.** En el nivel 1 hay 13 casillas con candado de 15
   (`nivel_1_inicio.png`). Llena la pantalla de ruido y hace sentir el juego
   vacío. Basta con mostrar lo desbloqueado y un único «+».
5. **Atajos de teclado poco ergonómicos.** Plantar con F1–F7 y lanzar
   hechizos con 1–7 obliga a estirar la mano hasta la fila de funciones
   mientras se lanzan hechizos sin parar. Lo natural sería 1–7 para plantar
   y Q/W/E/R… para los hechizos, o al revés.
6. **En el nivel 5 el título queda cortado** por la barra superior: se ven
   letras recortadas en la franja de unos 90 px (`nivel_5_combate.png`).
7. **Ajustes:**
   - Formatos mezclados: «0.0%», «100.0%» y «100%» (Ambiente).
   - «Tamaño de interfaz» usa otra fuente.
   - Las teclas aparecen en inglés («Left Mouse Button») dentro de una
     interfaz en español.
   - «HUD de depuración» no debería estar en los ajustes del jugador.
8. **El fondo del menú no cubre los 1920 px.** Queda una franja gris de unos
   45 px a la derecha (`00_menu.png`).
9. **Iconografía críptica:** «E» y «F» para los atajos, «||» para las
   barreras de Terra y el pozo «0/5». Nada de esto se entiende sin el Códice.

## 6. El juego en general

> **Actualización:**
> - **Progreso (hecho):** cada nivel da de 1 a 3 estrellas según la vida final
>   del Árbol Madre (1 por ganar, 2 desde la mitad, 3 desde el 90 %). Se guarda
>   la mejor marca por partida, la victoria las muestra y el menú de partidas
>   permite rejugar cualquier nivel alcanzado viendo sus estrellas. Con la
>   dificultad actual, el plan de referencia suele sacar 2: la tercera exige
>   jugar mejor.
> - **Identidad visual (pendiente):** necesita arte de tiles, caminos y
>   decorado a la altura del menú; no es algo que se resuelva con código.
> - **Enseñar sin texto (pendiente):** requiere rediseñar la primera ronda de
>   cada nivel y probarlo con jugadores.

Texto original:

- **Falta identidad jugable.** La propuesta, árboles que defienden la
  naturaleza contra espíritus elementales, es simpática y el arte del menú
  la vende bien. Pero dentro de los niveles todo se ve como prototipo:
  casillas planas, caminos lisos y sprites pequeños. El arte del menú
  promete más de lo que el juego enseña.
- **No hay progreso entre niveles.** El jugador no conserva nada salvo los
  desbloqueos, y no hay estrellas, puntuación ni rejugabilidad. Si además
  el reto es nulo, no hay motivo para volver a un nivel.
- **Se enseña con texto.** Cada nivel abre con un párrafo de consejo
  («Aqua produce agua en casillas azules. Combina Natura y Flamma…»). Sería
  mejor que el mapa y la primera ronda obligaran a descubrirlo.
- **Lo bueno, que hay que conservar:** el clima como modificador por nivel,
  los atajos por elemento, la vista previa de la ronda, el Códice, la pausa
  con guía, el soporte de mando y la escala de interfaz. Son buenas
  ideas que hoy no lucen porque el núcleo no aprieta.

## Prioridades sugeridas

1. **Dificultad real:** más bestias y más rondas, hechizos con recarga larga
   y un tope al pozo. Objetivo: que el plan de referencia termine con 8–14
   de vida, no con 20.
2. **Investigar la ronda infinita** del nivel 6.
3. **Más casillas de plantado, o plantado libre** con restricciones de
   terreno en lugar de casillas fijas.
4. **Al menos 4–5 recorridos distintos**, con bifurcaciones o varias entradas.
5. **HUD:** quitar la franja vacía, centrar el tablero, bestias al doble de
   tamaño y fuera los candados.
6. **Equilibrio de los árboles:** bajar Venenum, dar sentido a mejorar Aqua
   y a mejorar Terra.
7. **Pulido de ajustes y menú:** porcentajes, fuente, teclas en español y
   la franja gris.

## Límites de esta crítica

Las simulaciones usan un bot con estrategia fija y casillas elegidas a
mano. Un jugador humano novato lo hará peor, pero que un plan sencillo no
reciba daño en ningún nivel sigue indicando falta de presión. No probé la
sensación de juego con mando ni con ratón en tiempo real, no escuché el
audio, y las capturas en combate se tomaron a velocidad x4.

class_name Ajustes
extends RefCounted
## Todo lo que se quiera "tunear" vive acá, como en ajustes.py y datos.py del juego 2D.

# --- Personajes ---
## velocidad: metros por segundo. cadencia: s entre disparos. bala: velocidad y s que dura en el aire.
## (en el 2D el fusil tarda 0.8 s: con mira libre se sentía lento)
const PERSONAJES := {
	byte = {nombre = "BYTE HUNTER", color = Color8(90, 170, 255), vida = 100.0, velocidad = 6.8, danio = 10.0, cadencia = 0.32,
		bala = [75.0, 3.0], forma = "fusil", perdigones = 1, abanico = 0.0, especial = "TIRO STRIKE",
		detalle = "Fusil parejo a cualquier distancia. El Tiro Strike atraviesa a todos en línea."},
	jade = {nombre = "JADE", color = Color8(140, 255, 150), vida = 100.0, velocidad = 7.6, danio = 6.5, cadencia = 0.18,
		bala = [70.0, 3.0], forma = "pistola", perdigones = 1, abanico = 0.8, especial = "PULSO",
		detalle = "Dispara el doble de rápido. El Pulso borra las balas y aturde a todos los que están cerca."},
	kratos = {nombre = "KRATOS", color = Color8(255, 90, 60), vida = 150.0, velocidad = 5.6, danio = 17.0, cadencia = 0.7,
		bala = [40.0, 2.2], forma = "bola", perdigones = 1, abanico = 0.0, especial = "ESPADAZO",
		detalle = "Aguanta más que nadie. Su bola de fuego explota y el Espadazo barre todo lo que tiene cerca, balas incluidas."},
	bellum = {nombre = "BELLUM", color = Color8(255, 120, 110), vida = 120.0, velocidad = 6.2, danio = 6.0, cadencia = 0.75,
		bala = [62.0, 0.32], forma = "perdigon", perdigones = 6, abanico = 4.0, especial = "MURALLA",
		detalle = "Escopeta letal de cerca. La Muralla frena las balas y empuja a los enemigos."},
	ferox = {nombre = "FEROX", color = Color8(80, 255, 224), vida = 80.0, velocidad = 8.4, danio = 13.0, cadencia = 0.48,
		bala = [42.0, 2.0], forma = "disco", perdigones = 1, abanico = 0.0, especial = "ESTAMPIDA",
		detalle = "Su disco salta a otros dos enemigos. La Estampida atraviesa hasta cinco de una corrida."},
}
## Armas de la tienda (se pagan con cristales). `modelo`: de qué personaje es el arma modelada. `tiro` pisa el disparo del personaje; su especial no cambia.
const ARMAS := {
	pistola = {nombre = "PISTOLA", modelo = "jade", precio = 15, detalle = "Rápida y liviana. Poco daño, pero no para de disparar.",
		tiro = {danio = 5.0, cadencia = 0.16, bala = [70.0, 3.0], forma = "pistola", perdigones = 1, abanico = 0.8}},
	fusil = {nombre = "FUSIL", modelo = "byte", precio = 30, detalle = "Parejo a cualquier distancia.",
		tiro = {danio = 10.0, cadencia = 0.32, bala = [75.0, 3.0], forma = "fusil", perdigones = 1, abanico = 0.0}},
	escopeta = {nombre = "ESCOPETA", modelo = "bellum", precio = 45, detalle = "Seis perdigones: letal de cerca, floja de lejos.",
		tiro = {danio = 6.0, cadencia = 0.75, bala = [62.0, 0.32], forma = "perdigon", perdigones = 6, abanico = 4.0}},
	disco = {nombre = "LANZADISCOS", modelo = "ferox", precio = 60, detalle = "El disco rebota y salta a otros enemigos.",
		tiro = {danio = 13.0, cadencia = 0.48, bala = [42.0, 2.0], forma = "disco", perdigones = 1, abanico = 0.0}},
	bola = {nombre = "LANZAFUEGO", modelo = "kratos", precio = 80, detalle = "Bola de fuego lenta que explota. Pega fuerte.",
		tiro = {danio = 17.0, cadencia = 0.7, bala = [40.0, 2.2], forma = "bola", perdigones = 1, abanico = 0.0}},
}
## Capítulo al que hay que llegar en la historia para usar a cada uno en el arcade.
const DESBLOQUEO := {byte = 1, jade = 3, kratos = 5, bellum = 12, ferox = 14}
## Capítulo al que hay que llegar para equipar a cada uno en la tienda: no se muestra a nadie antes de conocerlo.
const EN_TIENDA := {byte = 1, jade = 3, kratos = 5, bellum = 10, ferox = 10}
## Lo que dispara la nave, la maneje quien la maneje y lleve el arma que lleve.
const CANON_NAVE := {danio = 10.0, cadencia = 0.32, bala = [75.0, 3.0], forma = "fusil", perdigones = 1, abanico = 0.0}
## Cristales por superar una oleada del arcade. Cada quinta oleada paga más. (Comprar todo cuesta 230.)
const CRISTALES_OLEADA := 1
const CRISTALES_QUINTA := 3
const BOLA_RADIO := 3.2            # la bola de fuego de Kratos explota
const ESPADAZO_RADIO := 7.5
const ESPADAZO_DANIO := 55.0
const FRENO_APUNTANDO := 0.53
const PULSO_RADIO := 24.0
const PULSO_ATURDE := 3.0
const MURALLA_RADIO := 4.2
const MURALLA_DURACION := 5.0
const ESTAMPIDA_BLANCOS := 5
const ESTAMPIDA_ALCANCE := 16.0
const ESTAMPIDA_DANIO := 45.0
const VIDA_CRITICA := 20.0

const ESQUIVE_VELOCIDAD := 14.0
const ESQUIVE_DURACION := 0.36     # s en los que nada te pega
const ESQUIVE_ESPERA := 0.85
const ENERGIA_MAX := 100.0
const ENERGIA_OLEADA := 50.0       # el especial se llena cada dos oleadas
const ENERGIA_ESQUIVE := 12.0      # por atravesar una bala esquivando
const DANIO_ESPECIAL := 60.0
const RADIO_ESPECIAL := 2.0

# --- Cámara ---
const SENSIBILIDAD := 0.0024
const CAMARA_DISTANCIA := 4.3
const CAMARA_APUNTANDO := 2.9
const CAMPO_VISUAL := 70.0
const CAMPO_APUNTANDO := 48.0

# --- Enemigos (vida, daño y XP del juego 2D) ---
const ESTAMPIDA_SUELTOS := 4        # con tantos Zyraks sueltos, la estampida no larga más
const VISTA := 32.0                # m a los que un enemigo apostado ve al jugador (salvo que tenga su propia `vista`)
const ENEMIGOS := {
	raptor = {vida = 20.0, danio = 10.0, contacto = 10.0, velocidad = 3.4, cadencia = 2.1, bala = 17.0,
		xp = 25, color = Color8(255, 105, 180), radio = 0.55, alto = 2.1},
	crawler = {vida = 30.0, danio = 10.0, contacto = 10.0, velocidad = 2.7, cadencia = 2.9, bala = 12.0,
		xp = 40, color = Color8(40, 150, 70), radio = 0.85, alto = 2.1},
	zyrak = {vida = 5.0, danio = 4.0, contacto = 10.0, velocidad = 17.0, cadencia = 9.0, bala = 0.0,
		xp = 30, color = Color8(40, 140, 255), radio = 0.8, alto = 1.6},
	# Khar (Parte 2). `como`: qué conducta usan
	guardia = {vida = 25.0, danio = 9.0, contacto = 10.0, velocidad = 3.7, cadencia = 1.9, bala = 19.0,
		xp = 35, color = Color8(255, 200, 60), radio = 0.55, alto = 2.1, como = "raptor"},
	escudo = {vida = 25.0, danio = 9.0, contacto = 12.0, velocidad = 3.1, cadencia = 2.1, bala = 17.0, escudo = 3,
		xp = 45, color = Color8(90, 190, 255), radio = 0.6, alto = 2.1, como = "raptor"},
	elite = {vida = 40.0, danio = 8.0, contacto = 12.0, velocidad = 4.6, cadencia = 1.9, bala = 21.0,
		xp = 55, color = Color8(190, 170, 180), radio = 0.55, alto = 2.1, como = "raptor"},
	dron = {vida = 15.0, danio = 9.0, contacto = 8.0, velocidad = 4.2, cadencia = 3.2, bala = 0.0,
		xp = 30, color = Color8(120, 200, 255), radio = 0.6, alto = 1.0, vuela = 2.6},
	igneo = {vida = 5.0, danio = 4.0, contacto = 10.0, velocidad = 16.0, cadencia = 9.0, bala = 0.0,
		xp = 35, color = Color8(255, 90, 20), radio = 0.8, alto = 1.6, como = "zyrak"},
	# Abaddon (Parte 3): la conducta está en criatura.gd. `vista`: a cuánto se despierta
	diablillo = {vida = 12.0, danio = 6.0, contacto = 6.0, velocidad = 5.6, cadencia = 9.0, bala = 0.0,
		xp = 20, color = Color("ff5a3a"), radio = 0.42, alto = 1.5, tam = 0.74, abaddon = true},
	cornudo = {vida = 70.0, danio = 10.0, contacto = 16.0, velocidad = 18.0, cadencia = 9.0, bala = 0.0,
		xp = 60, color = Color("c85a3a"), radio = 0.95, alto = 2.0, tam = 1.3, abaddon = true},
	gargola = {vida = 28.0, danio = 11.0, contacto = 8.0, velocidad = 6.0, cadencia = 9.0, bala = 0.0,
		xp = 45, color = Color("9a9aa8"), radio = 0.6, alto = 2.0, vuela = -1.0, vista = 10.0, abaddon = true},
	brujo = {vida = 38.0, danio = 9.0, contacto = 6.0, velocidad = 3.0, cadencia = 3.8, bala = 0.0,
		xp = 70, color = Color("6aff5a"), radio = 0.55, alto = 2.2, abaddon = true},
	oyente = {vida = 80.0, danio = 0.0, contacto = 20.0, velocidad = 8.0, cadencia = 9.0, bala = 0.0,
		xp = 60, color = Color("d8c8b8"), radio = 0.85, alto = 2.1, tam = 1.15, vista = 0.0, abaddon = true},
	caza = {vida = 20.0, danio = 8.0, contacto = 14.0, velocidad = 20.0, cadencia = 1.5, bala = 30.0,
		xp = 40, color = Color8(255, 120, 60), radio = 1.5, alto = 1.6, vuela = 0.0},
	resto = {vida = 35.0, danio = 0.0, contacto = 14.0, velocidad = 28.0, cadencia = 9.0, bala = 0.0,
		xp = 20, color = Color8(150, 145, 160), radio = 1.7, alto = 2.4, vuela = 0.0, como = "asteroide"},
	avispa = {vida = 20.0, danio = 8.0, contacto = 12.0, velocidad = 21.0, cadencia = 1.6, bala = 28.0,
		xp = 40, color = Color8(255, 110, 70), radio = 1.4, alto = 1.6, vuela = 0.0, como = "caza"},
	asteroide = {vida = 30.0, danio = 0.0, contacto = 16.0, velocidad = 26.0, cadencia = 9.0, bala = 0.0,
		xp = 20, color = Color8(150, 130, 125), radio = 1.7, alto = 2.4, vuela = 0.0},
}

# --- Oleadas (la misma cuenta que escena_infinita.py) ---
## tipo, oleada en la que aparece, lo que cuesta, máximo por oleada, cómo es
const TROPAS := [
	["raptor", 1, 1.0, 99, "RAPTOR: se planta lejos y te tira"],
	["crawler", 2, 1.5, 99, "CRAWLER: aguanta varios tiros y viene a chocarte"],
	["zyrak", 3, 1.5, 5, "ZYRAK: marca una línea roja y embiste. ¡Salí de ahí!"],
]
const PUNTOS_INICIALES := 4.0
const PUNTOS_POR_OLEADA := 1.5
const MAX_TROPAS := 24
const DESCANSO := 3.0
const CURA_OLEADA := 10.0
const XP_DISPARO_RECIBIDO := 15
const XP_RACHA := {3: 10, 7: 30}

const POWERUPS := {cadencia = 20.0, danio = 15.0, defensa = 13.0}    # segundos
const DURACION_ITEM := 14.0

## Los jefes de la historia usan el mismo formato que las tropas.
const JEFES := {
	vorr = {vida = 520.0, danio = 9.0, contacto = 16.0, velocidad = 4.2, cadencia = 1.6, bala = 20.0,
		xp = 200, color = Color8(255, 105, 200), radio = 0.8, alto = 3.0},
	madre = {vida = 850.0, danio = 11.0, contacto = 18.0, velocidad = 3.2, cadencia = 1.6, bala = 13.0,
		xp = 300, color = Color("5adf4a"), radio = 1.7, alto = 4.4, modelo = "crawler", tam = 2.1},
	alfa = {vida = 800.0, danio = 11.0, contacto = 18.0, velocidad = 6.0, cadencia = 1.6, bala = 18.0,
		xp = 350, color = Color("20a8ff"), radio = 1.5, alto = 3.2, modelo = "zyrak", tam = 2.0, lejos = 18.0, cerca = 9.0},
	kratos = {vida = 1150.0, danio = 12.0, contacto = 18.0, velocidad = 4.6, cadencia = 1.6, bala = 17.0,
		xp = 600, color = Color("ff5a3a"), radio = 1.0, alto = 3.3, tam = 1.55, lejos = 17.0, cerca = 7.0},
	cazadora = {vida = 800.0, danio = 8.0, contacto = 20.0, velocidad = 9.0, cadencia = 1.6, bala = 32.0,
		xp = 400, color = Color("ff8a2a"), radio = 5.0, alto = 5.0, tam = 1.0, vuela = 0.0},
	drax = {vida = 700.0, danio = 10.0, contacto = 17.0, velocidad = 4.4, cadencia = 1.6, bala = 20.0,
		xp = 400, color = Color("5abeff"), radio = 0.85, alto = 3.1, tam = 1.45},
	sarn = {vida = 850.0, danio = 10.0, contacto = 16.0, velocidad = 5.2, cadencia = 1.6, bala = 22.0,
		xp = 450, color = Color("d0c0d8"), radio = 0.8, alto = 3.0, tam = 1.4, lejos = 16.0},
	skarn = {vida = 750.0, danio = 10.0, contacto = 14.0, velocidad = 4.8, cadencia = 1.6, bala = 20.0,
		xp = 500, color = Color("d8a83a"), radio = 0.8, alto = 3.0, tam = 1.4, lejos = 16.0, cerca = 8.0},
	malgar = {vida = 1200.0, danio = 12.0, contacto = 20.0, velocidad = 4.4, cadencia = 1.6, bala = 18.0,
		xp = 1200, color = Color("ff6a3a"), radio = 1.6, alto = 5.2, tam = 2.5, lejos = 17.0, cerca = 8.0},
	sombra = {vida = 1300.0, danio = 12.0, contacto = 18.0, velocidad = 5.0, cadencia = 1.6, bala = 18.0,
		xp = 800, color = Color("a05aff"), radio = 1.0, alto = 3.3, tam = 1.55, lejos = 17.0, cerca = 7.0},
}

const TECLAS := {
	adelante = KEY_W, atras = KEY_S, izquierda = KEY_A, derecha = KEY_D,
	disparar = KEY_P, esquivar = KEY_SPACE, especial = KEY_E, pausa = KEY_M, reiniciar = KEY_R, salir = KEY_T,
	relevar = KEY_TAB, linterna = KEY_F, gancho = KEY_Q, despacio = KEY_SHIFT, hombro = KEY_V,
	arriba = KEY_UP, abajo = KEY_DOWN,
}


## Los números de un personaje con un arma de la tienda en la mano ("" = la suya).
static func con_arma(quien: String, arma: String) -> Dictionary:
	return PERSONAJES[quien].merged(ARMAS[arma].tiro, true) if ARMAS.has(arma) else PERSONAJES[quien]


static func registrar_teclas() -> void:
	for accion: String in TECLAS:
		if InputMap.has_action(accion):
			continue
		InputMap.add_action(accion)
		_sumar_tecla(accion, TECLAS[accion])
	_sumar_boton("disparar", MOUSE_BUTTON_LEFT)
	_sumar_boton("apuntar", MOUSE_BUTTON_RIGHT)
	_sumar_tecla("pausa", KEY_ESCAPE)


static func _sumar_tecla(accion: String, tecla: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = tecla
	InputMap.action_add_event(accion, e)


static func _sumar_boton(accion: String, boton: MouseButton) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)
	var e := InputEventMouseButton.new()
	e.button_index = boton
	InputMap.action_add_event(accion, e)


## Vida y daño crecen sin tope; velocidad y cadencia, con tope.
static func escala(oleada: int) -> Dictionary:
	var n := oleada - 1
	return {vida = 1.0 + 0.06 * n, danio = 1.0 + 0.03 * n, velocidad = minf(1.5, 1.0 + 0.02 * n),
		cadencia = maxf(0.6, 1.0 - 0.015 * n), aparicion = maxf(0.4, 1.0 - 0.025 * n),
		xp = minf(3.0, 1.0 + 0.05 * n)}


static func armar_oleada(oleada: int) -> Array[String]:
	var puntos := PUNTOS_INICIALES + PUNTOS_POR_OLEADA * (oleada - 1)
	var elegidas: Array[String] = []
	for t in TROPAS:
		if t[1] == oleada:                     # la que se estrena aparece seguro
			elegidas.append(t[0])
			puntos -= t[2]
	while elegidas.size() < MAX_TROPAS:
		var posibles := TROPAS.filter(func(t): return t[1] <= oleada and t[2] <= puntos and elegidas.count(t[0]) < t[3])
		if posibles.is_empty():
			break
		var t: Array = posibles.pick_random()
		elegidas.append(t[0])
		puntos -= t[2]
	elegidas.shuffle()
	return elegidas

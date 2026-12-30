class_name Ajustes
extends RefCounted
## Todo lo que se quiera "tunear" vive acá, como en ajustes.py y datos.py del juego 2D.

# --- Jugador (Byte Hunter) ---
const VIDA := 100.0
const VELOCIDAD := 6.8             # metros por segundo
const VELOCIDAD_APUNTANDO := 3.6
const DANIO := 10.0
const CADENCIA := 0.32             # s entre disparos (en el 2D es 0.8: con mira libre se sentía lento)
const VELOCIDAD_BALA := 75.0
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
const ENEMIGOS := {
	raptor = {vida = 20.0, danio = 10.0, contacto = 10.0, velocidad = 3.4, cadencia = 2.1, bala = 17.0,
		xp = 25, color = Color8(255, 105, 180), radio = 0.55, alto = 2.1},
	crawler = {vida = 30.0, danio = 10.0, contacto = 10.0, velocidad = 2.7, cadencia = 2.9, bala = 12.0,
		xp = 40, color = Color8(40, 150, 70), radio = 0.85, alto = 2.1},
	zyrak = {vida = 5.0, danio = 4.0, contacto = 10.0, velocidad = 17.0, cadencia = 9.0, bala = 0.0,
		xp = 30, color = Color8(40, 140, 255), radio = 0.8, alto = 1.6},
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

const TECLAS := {
	adelante = KEY_W, atras = KEY_S, izquierda = KEY_A, derecha = KEY_D,
	disparar = KEY_P, esquivar = KEY_SPACE, especial = KEY_E, pausa = KEY_M, reiniciar = KEY_R,
}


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
